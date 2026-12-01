// Rendernote page: views, playback, mixer, click and loop, on plain Web Audio.
// Everything it needs is in the #rn-data block written by build.py:
//   midi.tracks [{name, program, notes: [[start, end, key, velocity]]}]  (in quarter notes)
//   midi.tempos [[beat, bpm]], midi.meter [numerator, denominator], midi.key [sharps (flats < 0), minor 0/1]
//   sounds {program: [{lo, hi, root, tune, rate, loop, format, audio}]}
//   files {filename: base64}, views [names], version
//   languages [[code, label]] for the words, if more than one; fileLanguage {filename: code}
//   grey [part names] drawn in grey to white in Ribbons

const D = JSON.parse(document.getElementById("rn-data").textContent);
const tracks = D.midi.tracks;
const [num, den] = D.midi.meter;
const BEAT = 4 / den;                 // quarter notes per beat
const BAR = num * BEAT;               // quarter notes per bar
// The click is high at the start of each group: in 6/8, 9/8 and 12/8 the eighths go in threes
// (high low low, high low low), otherwise the bar is one group.
const GROUP = (den === 8 && num % 3 === 0 && num > 3 ? 3 : num) * BEAT;
const starts = (b, span) => Math.abs(b / span - Math.round(b / span)) < 1e-6;
const lastBeat = Math.max(...tracks.flatMap(t => t.notes.map(n => n[1])));
const $ = id => document.getElementById(id);

// ------------------------------------------------------------ settings
// Defaults, then this browser's last settings, then anything in the link.
const KEY = "rendernote:" + D.title;
const LANGS = D.languages || [];
const S = { view: "Score", lang: LANGS.length ? LANGS[0][0] : "", tempo: 100, swing: "off", lines: D.ribbons ? "on" : "off", click: "off", clickVol: 70, countIn: 1, loop: false,
            loopFrom: 1, loopTo: Math.max(1, Math.ceil(lastBeat / BAR)),
            vol: {}, mute: {}, solo: {} };
try { Object.assign(S, JSON.parse(localStorage.getItem(KEY) || "{}")); } catch (e) {}
const LINK = { view: "view", lang: "lang", tempo: "tempo", swing: "swing", lines: "ribbons", click: "click", clickVol: "clickvol", countIn: "countin" };
for (const [k, v] of new URLSearchParams(location.hash.slice(1))) {
  const name = Object.keys(LINK).find(n => LINK[n] === k) || (k === "lines" ? "lines" : null);   // "lines" was the old name for ribbons
  if (name) S[name] = typeof S[name] === "number" ? Number(v) : v;
  if (k === "loop") { const [a, b] = v.split("-").map(Number); Object.assign(S, { loop: true, loopFrom: a, loopTo: b || a }); }
  if (k === "mute") v.split(",").forEach(p => S.mute[p] = true);
  if (k === "solo") v.split(",").forEach(p => S.solo[p] = true);
}
if (!D.views.includes(S.view)) S.view = "Score";
if (!LANGS.some(([c]) => c === S.lang)) S.lang = LANGS.length ? LANGS[0][0] : "";

function save() {
  try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) {}
  const p = new URLSearchParams();
  for (const [name, k] of Object.entries(LINK)) if (name !== "lang" || LANGS.length) p.set(k, S[name]);
  if (S.loop) p.set("loop", `${S.loopFrom}-${S.loopTo}`);
  const muted = D.parts.filter(n => S.mute[n]), soloed = D.parts.filter(n => S.solo[n]);
  if (muted.length) p.set("mute", muted.join(","));
  if (soloed.length) p.set("solo", soloed.join(","));
  history.replaceState(null, "", "#" + p.toString());
}

// ------------------------------------------------------------ time
// Quarter-note beats <-> seconds through the score's tempo marks, at S.tempo percent.
const tempos = D.midi.tempos.length ? D.midi.tempos : [[0, 120]];
function secondsAt(beat) {
  let s = 0;
  for (let i = 0; i < tempos.length; i++) {
    const [b, bpm] = tempos[i], next = i + 1 < tempos.length ? tempos[i + 1][0] : Infinity;
    if (beat <= b) break;
    s += (Math.min(beat, next) - b) * 60 / bpm;
  }
  return s * 100 / S.tempo;
}
function beatAt(seconds) {
  const t = seconds * S.tempo / 100;
  let s = 0;
  for (let i = 0; i < tempos.length; i++) {
    const [b, bpm] = tempos[i], next = i + 1 < tempos.length ? tempos[i + 1][0] : Infinity;
    const span = (next - b) * 60 / bpm;
    if (t <= s + span) return b + (t - s) * bpm / 60;
    s += span;
  }
  return lastBeat;
}

// Swing: with it on, the second eighth of each beat comes a third of the way
// late (two-thirds into the beat, as in triplets). It moves playback only.
function swing(b) {
  if (S.swing !== "on") return b;
  const q = Math.floor(b + 1e-9), f = b - q;
  return q + (f < 0.5 ? f * 4 / 3 : 2 / 3 + (f - 0.5) * 2 / 3);
}
function unswing(b) {
  if (S.swing !== "on") return b;
  const q = Math.floor(b + 1e-9), f = b - q;
  return q + (f < 2 / 3 ? f * 3 / 4 : 0.5 + (f - 2 / 3) * 3 / 2);
}

// ------------------------------------------------------------ sound
let ctx, master, clickBus, buses = [], banks = {};

function decodeBase64(b64) {
  const bin = atob(b64), bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  return bytes.buffer;
}

async function startAudio() {
  if (ctx) { if (ctx.state !== "running") await ctx.resume(); return; }
  ctx = new (window.AudioContext || window.webkitAudioContext)();
  master = ctx.createGain(); master.gain.value = 0.8; master.connect(ctx.destination);
  clickBus = ctx.createGain(); clickBus.connect(master);
  buses = tracks.map(() => { const g = ctx.createGain(); g.connect(master); return g; });
  mix();
  for (const [prog, zones] of Object.entries(D.sounds)) {
    try {
      banks[prog] = await Promise.all(zones.map(async z => {
        let buffer;
        if (z.format === "ogg") buffer = await ctx.decodeAudioData(decodeBase64(z.audio));
        else {
          const pcm = new Int16Array(decodeBase64(z.audio));
          buffer = ctx.createBuffer(1, pcm.length, z.rate);
          const ch = buffer.getChannelData(0);
          for (let i = 0; i < pcm.length; i++) ch[i] = pcm[i] / 32768;
        }
        return { ...z, buffer };
      }));
    } catch (e) { console.warn("Rendernote: using a plain synth for program", prog, e); }
  }
}

function mix() {
  if (!ctx) return;
  const soloing = D.parts.some(n => S.solo[n]);
  tracks.forEach((t, i) => {
    const on = soloing ? S.solo[t.name] : !S.mute[t.name];
    buses[i].gain.value = on ? (S.vol[t.name] ?? 80) / 100 : 0;
  });
  clickBus.gain.value = S.clickVol / 100;
}

let sounding = [];
function voice(track, key, velocity, start, end) {
  const amp = 0.25 + 0.6 * velocity / 127;
  const g = ctx.createGain();
  g.connect(buses[track]);
  g.gain.setValueAtTime(0, start);
  g.gain.linearRampToValueAtTime(amp, start + 0.012);
  g.gain.setValueAtTime(amp, end);
  g.gain.linearRampToValueAtTime(0, end + 0.08);
  const zone = (banks[tracks[track].program] || []).find(z => z.lo <= key && key <= z.hi);
  let src;
  if (zone) {
    src = ctx.createBufferSource();
    src.buffer = zone.buffer;
    src.playbackRate.value = 2 ** (((key - zone.root) * 100 + zone.tune) / 1200);
    if (zone.loop) {
      src.loop = true;
      src.loopStart = zone.loop[0] / zone.rate;
      src.loopEnd = zone.loop[1] / zone.rate;
    }
  } else {
    src = ctx.createOscillator();
    src.type = "triangle";
    src.frequency.value = 440 * 2 ** ((key - 69) / 12);
  }
  src.connect(g);
  src.start(start);
  src.stop(end + 0.1);
  sounding.push(src);
}

function tick(time, downbeat) {
  const o = ctx.createOscillator(), g = ctx.createGain();
  o.frequency.value = downbeat ? 1760 : 1320;
  g.gain.setValueAtTime(0, time);
  g.gain.linearRampToValueAtTime(downbeat ? 1 : 0.6, time + 0.002);
  g.gain.exponentialRampToValueAtTime(0.001, time + 0.05);
  o.connect(g); g.connect(clickBus);
  o.start(time); o.stop(time + 0.06);
  sounding.push(o);
}

// ------------------------------------------------------------ playback
// The count-in before `from`: `countIn` bars of clicks, on the beat at or before `from` so they stay
// on the beat when playing from a note between beats, at the tempo there; `gap` is from that beat to `from`.
function countInAt(from, countIn) {
  const onBeat = Math.floor(from / BEAT + 1e-6) * BEAT;
  const each = secondsAt(onBeat) - secondsAt(Math.max(0, onBeat - BEAT)) || 60 / tempos[0][1] * BEAT * 100 / S.tempo;
  const gap = secondsAt(from) - secondsAt(onBeat), beats = countIn * num;
  return { onBeat, each, gap, beats, lead: beats * each + gap };
}

// One pass from `from` to `to` (quarter-note beats), starting at audio time t0.
function schedule(from, to, t0, countIn) {
  const at = b => t0 + secondsAt(b) - secondsAt(from);
  if (countIn) {
    const { onBeat, each, gap, beats } = countInAt(from, countIn);
    // each click is high where its beat would start a group (or bar), so the accents line up
    // with the music even when playing from the middle of a bar
    for (let i = 0; i < beats; i++) tick(t0 - gap - (beats - i) * each, starts(onBeat - (beats - i) * BEAT, GROUP));
  }
  if (S.click !== "off") {
    for (let b = Math.ceil(from / BEAT - 1e-6) * BEAT; b < to - 1e-6; b += BEAT) {
      if (S.click === "beat" || starts(b, BAR)) tick(at(b), starts(b, GROUP));
    }
  }
  tracks.forEach((t, i) => {
    for (const [s, e, key, vel] of t.notes) {
      if (s >= from - 1e-6 && s < to - 1e-6) voice(i, key, vel, at(swing(s)), at(swing(Math.min(e, to + 0.5))));
    }
  });
}

let play = null;   // {t0, from, to} of the pass now sounding
let timer = null;

async function playFrom(beat) {
  stop();
  await startAudio();
  const loopA = (S.loopFrom - 1) * BAR, loopB = S.loopTo * BAR;
  const looping = S.loop && loopB > loopA;
  if (looping && (beat < loopA || beat >= loopB)) beat = loopA;
  const to = looping ? loopB : lastBeat;
  const countIn = Number(S.countIn);
  const lead = countIn ? countInAt(beat, countIn).lead : 0;
  const t0 = ctx.currentTime + 0.1 + lead;
  schedule(beat, to, t0, countIn);
  play = { t0, from: beat, to };
  $("play").textContent = "Stop";
  timer = setInterval(() => {
    const end = play.t0 + secondsAt(play.to) - secondsAt(play.from);
    if (looping && ctx.currentTime > end - 1) {          // queue the next time round
      schedule(loopA, loopB, end, 0);
      play = { t0: end, from: loopA, to: loopB };
    } else if (!looping && ctx.currentTime > end + 1) stop();
  }, 200);
}

function stop() {
  clearInterval(timer); timer = null;
  for (const s of sounding) { try { s.stop(); } catch (e) {} }
  sounding = [];
  play = null;
  $("play").textContent = "Play";
  document.querySelectorAll(".rn-note.on").forEach(n => n.classList.remove("on"));
  $("where").textContent = "Tap a note to play from it";
}

// ------------------------------------------------------------ the score on screen
// Each view is engraved three times: an A4-width page, a 100 mm page for phones,
// and the whole piece on one line for Ribbons; and again for each language of the words.
const NARROW = 700;   // px: below this the phone engraving is shown
const moving = () => S.lines === "on";
const pageLayout = () => innerWidth < NARROW ? "narrow" : "wide";
const layout = () => moving() ? "line" : pageLayout();
const views = {};
const viewKey = (name, lay) => name + "/" + lay + "/" + S.lang;
const current = () => views[viewKey(S.view, layout())];
document.querySelectorAll(".view").forEach(v => {
  views[v.dataset.view + "/" + v.dataset.layout + "/" + v.dataset.lang] = {
    el: v, svg: v.querySelector("svg"),
    notes: [...v.querySelectorAll(".rn-note")].map(el => ({ el, s: +el.dataset.start, e: +el.dataset.end })),
  };
});

function showView(name) {
  S.view = name;
  for (const [n, v] of Object.entries(views)) v.el.hidden = n !== viewKey(name, layout());
  document.body.classList.toggle("moving", moving());
  $("stage").hidden = !moving();
  if (moving()) fitLine(current());
  document.querySelectorAll("#tabs button").forEach(b => b.setAttribute("aria-pressed", b.dataset.view === name));
  document.querySelectorAll("#langs button").forEach(b => b.setAttribute("aria-pressed", b.dataset.lang === S.lang));
  listFiles();
  save();
}

// ------------------------------------------------------------ Ribbons
// The score on one line slides right to left past a fixed playhead, and above it
// each part is a coloured line of its pitches, drawn to the same scale, so a note
// in the score sits straight under its stretch of line.
// Colours run with frequency like light: the highest part blue, then green and yellow, the lowest red.
// Parts the score names as grey (drones, ostinatos) run from grey, the lowest, to white, the highest.
// With tab, the notes are coloured by string the same way, the highest string blue.
const canvas = $("lines");
const allKeys = tracks.flatMap(t => t.notes.map(n => n[2]));
const lowKey = Math.min(...allKeys) - 2, highKey = Math.max(...allKeys) + 2;
const meanKey = t => t.notes.reduce((a, n) => a + n[2], 0) / t.notes.length;
const byHeight = tracks.map((t, i) => i).sort((a, b) => meanKey(tracks[b]) - meanKey(tracks[a]));
const isGrey = i => (D.grey || []).includes(tracks[i].name);
const spread = (list, top, bottom, into) => list.forEach((i, rank) => into[i] = list.length > 1 ? top - (top - bottom) * rank / (list.length - 1) : top);
const hue = {}, grey = {};
spread(byHeight.filter(i => !isGrey(i)), 215, 0, hue);
spread(byHeight.filter(isGrey), 92, 58, grey);
// With tab, each note takes the colour of the string it's played on instead:
// the highest string blue, down to the lowest red.
const onString = new Map();             // "start pitch" -> hue
for (const v of Object.values(views)) for (const { el } of v.notes) {
  const { string, strings, start, pitch } = el.dataset;
  if (string) onString.set(`${+start} ${pitch}`, strings > 1 ? 215 * (strings - string) / (strings - 1) : 215);
}
// a part's colour: hsla for a coloured part, or its grey, lighter while sounding, darker once past
const colour = (i, shade, alpha, h = hue[i]) => i in grey ? `hsla(0, 0%, ${Math.min(100, grey[i] + (shade - 52) * 0.6)}%, ${alpha})`
                                                          : `hsla(${h}, 85%, ${shade}%, ${alpha})`;
let cursor = 0;          // the beat at the playhead when nothing is playing
// The key's home note (the tonic), for a guide line at each octave of it.
const [sharps, minor] = D.midi.key || [0, 0];
const tonic = ((sharps * 7 + (minor ? 9 : 0)) % 12 + 12) % 12;
const tonicName = (sharps < 0 ? ["C", "D♭", "D", "E♭", "E", "F", "G♭", "G", "A♭", "A", "B♭", "B"]
                              : ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"])[tonic];

// Size the one-line score like the pages (smaller if the lines and score together
// wouldn't fit the window), make the lines as tall as the score, and measure where
// each beat falls along the line.
function fitLine(v) {
  if (!v.cropped) {        // the engraving keeps a page's height: trim it to the music
    v.svg.style.transform = "";
    const bb = v.svg.getBBox();
    v.svg.setAttribute("viewBox", `${bb.x - 1} ${bb.y - 1} ${bb.width + 2} ${bb.height + 2}`);
    v.cropped = true;
  }
  const vb = v.svg.viewBox.baseVal, page = views[viewKey("Score", pageLayout())].svg.viewBox.baseVal;
  const room = innerHeight - document.querySelector("header").getBoundingClientRect().height - 24;
  const scale = Math.min((Math.min(innerWidth, 1100) - 16) / page.width, room / 2 / vb.height);
  v.svg.style.width = vb.width * scale + "px";
  v.svg.style.height = vb.height * scale + "px";
  canvas.style.height = Math.max(120, vb.height * scale) + "px";
  v.svg.style.transform = "";
  const left = v.svg.getBoundingClientRect().left, at = new Map();
  for (const n of v.notes) {
    const x = n.el.getBoundingClientRect().left - left;
    if (!at.has(n.s) || x < at.get(n.s)) at.set(n.s, x);
  }
  // beats in time order with x always moving right: [[beat, x]]
  v.map = [];
  for (const [b, x] of [...at].sort((p, q) => p[0] - q[0])) if (!v.map.length || x > v.map[v.map.length - 1][1] + 0.5) v.map.push([b, x]);
  const [b0, x0] = v.map[0], [b1, x1] = v.map[v.map.length - 1];
  v.slope = v.map.length > 1 ? (x1 - x0) / (b1 - b0) : 40;
}

// beat -> x along the line, and back, between the measured notes
function along(map, slope, val, from, to) {
  if (val <= map[0][from]) return map[0][to] + (val - map[0][from]) * (from ? 1 / slope : slope);
  const last = map[map.length - 1];
  if (val >= last[from]) return last[to] + (val - last[from]) * (from ? 1 / slope : slope);
  let lo = 0, hi = map.length - 1;
  while (hi - lo > 1) { const mid = (lo + hi) >> 1; if (map[mid][from] <= val) lo = mid; else hi = mid; }
  const [p, q] = [map[lo], map[hi]];
  return p[to] + (val - p[from]) / (q[from] - p[from]) * (q[to] - p[to]);
}
const xOf = (v, beat) => along(v.map, v.slope, beat, 0, 1);
const beatOf = (v, x) => along(v.map, v.slope, x, 1, 0);
const headAt = w => w * (innerWidth < NARROW ? 0.2 : 0.3);

function drawLines(beat) {
  if (!moving()) return;
  const v = current();
  if (!v.map) fitLine(v);
  const dpr = devicePixelRatio || 1, w = canvas.clientWidth, h = canvas.clientHeight;
  if (canvas.width !== Math.round(w * dpr) || canvas.height !== Math.round(h * dpr)) { canvas.width = Math.round(w * dpr); canvas.height = Math.round(h * dpr); }
  const g = canvas.getContext("2d");
  g.setTransform(dpr, 0, 0, dpr, 0, 0);
  g.clearRect(0, 0, w, h);
  const head = headAt(w), shift = head - xOf(v, beat);
  v.svg.style.transform = `translateX(${shift}px)`;
  const x = b => xOf(v, b) + shift;
  const pad = Math.max(10, h * 0.06);
  const y = k => h - pad - (k - lowKey) / (highKey - lowKey) * (h - 2 * pad);
  const step = (h - 2 * pad) / (highKey - lowKey);     // px per semitone
  // a faint line at each octave of the tonic, labelled
  g.font = "12px system-ui, sans-serif"; g.textBaseline = "middle";
  for (let k = tonic; k <= 127; k += 12) {
    if (k < lowKey || k > highKey) continue;
    g.strokeStyle = "rgba(255,255,255,0.13)"; g.lineWidth = 1;
    g.beginPath(); g.moveTo(0, y(k)); g.lineTo(w, y(k)); g.stroke();
    g.fillStyle = "rgba(255,255,255,0.4)"; g.fillText(tonicName + (Math.floor(k / 12) - 1), 6, y(k) - 8);
  }
  // bar lines, very faint, where each bar starts in the score
  const first = Math.max(0, Math.floor(beatOf(v, xOf(v, beat) - head) / BAR) * BAR);
  for (let b = first; b <= lastBeat && x(b) < w; b += BAR) {
    g.strokeStyle = "rgba(255,255,255,0.07)";
    g.beginPath(); g.moveTo(x(b) - 6, 0); g.lineTo(x(b) - 6, h); g.stroke();
  }
  const focus = D.parts.includes(S.view) ? S.view : null;
  const thick = Math.max(4, Math.min(14, step * 0.8));
  for (const i of [...byHeight].reverse()) {
    const t = tracks[i], mine = !focus || t.name === focus;
    const width = focus ? (mine ? thick * 1.4 : thick * 0.5) : thick;
    let prev = null;
    for (const [s, e, key] of t.notes) {
      if (x(e) < -10) { prev = [s, e, key]; continue; }
      if (x(s) > w + 10) break;
      const past = e <= beat, on = s <= beat && beat < e;
      const light = on ? 64 : past ? 38 : 52, alpha = mine ? (past ? 0.55 : 1) : 0.28;
      const h = onString.get(`${s} ${key}`) ?? hue[i];
      g.strokeStyle = colour(i, light, alpha, h);
      g.lineCap = "round";
      // a thin slide from the note before, when one follows straight on from the other
      // (not with tab, where the notes move between strings and chords)
      if (!onString.size && prev && s - prev[1] < 0.01 && prev[2] !== key) {
        g.lineWidth = 2;
        g.beginPath(); g.moveTo(x(s) - 3, y(prev[2])); g.lineTo(x(s) + 3, y(key)); g.stroke();
      }
      g.lineWidth = width;
      g.shadowColor = on ? colour(i, 60, 1, h) : "transparent";
      g.shadowBlur = on ? 16 : 0;
      const a = x(s) + width / 2, z = Math.max(a, x(e) - width / 2 - 2);
      g.beginPath(); g.moveTo(a, y(key)); g.lineTo(z, y(key)); g.stroke();
      g.shadowBlur = 0;
      prev = [s, e, key];
    }
  }
  // the playhead
  g.strokeStyle = "rgba(255,255,255,0.75)"; g.lineWidth = 2;
  g.beginPath(); g.moveTo(head, 0); g.lineTo(head, h); g.stroke();
}

const shownBeat = () => play && ctx && ctx.currentTime >= play.t0 ? unswing(beatAt(secondsAt(play.from) + ctx.currentTime - play.t0)) : cursor;

// Tap the lines to play from there; when stopped, swipe or scroll sideways to look along.
canvas.addEventListener("click", e => {
  const v = current(), head = headAt(canvas.clientWidth);
  const b = beatOf(v, xOf(v, shownBeat()) + e.offsetX - head);
  playFrom(Math.max(0, Math.round(b / BEAT) * BEAT));
});
$("stage").parentElement.addEventListener("wheel", e => {
  if (!moving() || play || Math.abs(e.deltaX) <= Math.abs(e.deltaY)) return;
  e.preventDefault();
  const v = current();
  cursor = Math.max(0, Math.min(lastBeat, beatOf(v, xOf(v, cursor) + e.deltaX)));
}, { passive: false });

let lastScroll = 0;
function frame() {
  requestAnimationFrame(frame);
  if (!play || !ctx) { drawLines(cursor); return; }
  const now = ctx.currentTime;
  if (now < play.t0) { $("where").textContent = "Count-in"; drawLines(play.from); return; }
  const beat = unswing(beatAt(secondsAt(play.from) + now - play.t0));
  cursor = beat;
  drawLines(beat);
  $("where").textContent = `Bar ${Math.floor(beat / BAR) + 1}`;
  let first = null;
  for (const n of current().notes) {
    const on = n.s <= beat && beat < n.e;
    if (on !== n.el.classList.contains("on")) n.el.classList.toggle("on", on);
    if (on && !first) first = n.el;
  }
  // on the pages, keep the line that's playing just under the header
  if (!moving() && first && performance.now() - lastScroll > 700) {
    const top = first.getBoundingClientRect().top;
    const head = document.querySelector("header").getBoundingClientRect().bottom;
    if (top < head + 10 || top > innerHeight * 0.75) {
      scrollBy({ top: top - head - 60, behavior: "smooth" });
      lastScroll = performance.now();
    }
  }
}

// ------------------------------------------------------------ controls
// Downloads: the files for the words shown, and those with no words (the MIDI).
function listFiles() {
  const fileLang = D.fileLanguage || {};
  $("files").replaceChildren();
  Object.keys(D.files).filter(name => !fileLang[name] || fileLang[name] === S.lang).forEach((name, i) => {
    const a = document.createElement("a");
    a.textContent = name; a.href = "#"; a.download = name;
    a.onclick = e => {
      e.preventDefault();
      const type = name.endsWith(".pdf") ? "application/pdf" : "audio/midi";
      const url = URL.createObjectURL(new Blob([decodeBase64(D.files[name])], { type }));
      const link = document.createElement("a");
      link.href = url; link.download = name; link.click();
      setTimeout(() => URL.revokeObjectURL(url), 10000);
    };
    if (i) $("files").append(" · ");
    $("files").append(a);
  });
}

function setup() {
  for (const name of D.views) {
    const b = document.createElement("button");
    b.textContent = name === "Score" ? "Full score" : name;
    b.dataset.view = name;
    b.onclick = () => showView(name);
    $("tabs").append(b);
  }
  // a switch for the language of the words, when there's more than one
  for (const [code, label] of LANGS.length > 1 ? LANGS : []) {
    const b = document.createElement("button");
    b.textContent = label; b.dataset.lang = code; b.lang = code;
    b.onclick = () => { S.lang = code; showView(S.view); };
    $("langs").append(b);
  }
  $("play").onclick = () => play ? stop() : playFrom(S.loop ? (S.loopFrom - 1) * BAR : 0);
  $("from-top").onclick = () => playFrom(0);
  document.querySelector("main").addEventListener("click", e => {
    const note = e.target.closest(".rn-note");
    if (note) playFrom(+note.dataset.start);
  });

  const restart = () => { if (play) playFrom(play.from); };
  const bpm = () => Math.round(tempos[0][1] * S.tempo / 100);
  $("tempo").value = S.tempo;
  $("tempo-out").textContent = `${S.tempo}% (♩ = ${bpm()})`;
  $("tempo").oninput = e => { S.tempo = +e.target.value; $("tempo-out").textContent = `${S.tempo}% (♩ = ${bpm()})`; save(); };
  $("tempo").onchange = restart;
  $("lines-on").checked = moving();
  $("lines-on").onchange = e => { S.lines = e.target.checked ? "on" : "off"; showView(S.view); };
  $("swing").checked = S.swing === "on";
  $("swing").onchange = e => { S.swing = e.target.checked ? "on" : "off"; save(); restart(); };

  for (const t of tracks) {
    const name = document.createElement("span"); name.textContent = t.name;
    const vol = document.createElement("input");
    Object.assign(vol, { type: "range", min: 0, max: 100, step: 5, value: S.vol[t.name] ?? 80 });
    vol.oninput = () => { S.vol[t.name] = +vol.value; mix(); save(); };
    const toggle = (label, key) => {
      const b = document.createElement("button");
      b.textContent = label; b.title = key === "mute" ? "Mute" : "Solo";
      b.setAttribute("aria-pressed", !!S[key][t.name]);
      b.onclick = () => { S[key][t.name] = !S[key][t.name]; b.setAttribute("aria-pressed", S[key][t.name]); mix(); save(); };
      return b;
    };
    $("mixer").append(name, vol);
    if (tracks.length > 1) $("mixer").append(toggle("M", "mute"), toggle("S", "solo"));   // mute and solo only mean something with other parts
  }

  $("click").value = S.click;
  $("click").onchange = e => { S.click = e.target.value; save(); restart(); };
  $("click-vol").value = S.clickVol;
  $("click-vol").oninput = e => { S.clickVol = +e.target.value; mix(); save(); };
  $("count-in").value = S.countIn;
  $("count-in").onchange = e => { S.countIn = +e.target.value; save(); };
  $("loop-on").checked = S.loop;
  $("loop-from").value = S.loopFrom;
  $("loop-to").value = S.loopTo;
  $("loop-on").onchange = e => { S.loop = e.target.checked; save(); restart(); };
  $("loop-from").onchange = e => { S.loopFrom = Math.max(1, +e.target.value); save(); restart(); };
  $("loop-to").onchange = e => { S.loopTo = Math.max(S.loopFrom, +e.target.value); save(); restart(); };

  $("version").textContent = D.version;
  showView(S.view);
  let wasLayout = layout();
  // Ribbons is sized to the room under the controls, so measure again when either changes
  const refit = () => { if (moving()) { for (const v of Object.values(views)) v.map = null; fitLine(current()); } };
  new ResizeObserver(refit).observe(document.querySelector("header"));
  addEventListener("resize", () => {
    if (moving()) refit();
    else if (layout() !== wasLayout) { wasLayout = layout(); showView(S.view); }
  });
  requestAnimationFrame(frame);
}
setup();

// A different settings link pasted into the address bar: start again with it.
addEventListener("hashchange", () => location.reload());

// ------------------------------------------------------------ live reload
// When served by `rendernote serve`, reload (keeping the scroll position) after a rebuild.
if (location.protocol.startsWith("http")) {
  const y = sessionStorage.getItem(KEY + ":y");
  if (y) { scrollTo(0, +y); sessionStorage.removeItem(KEY + ":y"); }
  const poll = setInterval(async () => {
    try {
      const r = await fetch("__build", { cache: "no-store" });
      if (!r.ok) return clearInterval(poll);              // not `rendernote serve`: nothing to watch
      const v = await r.text();
      if (v && v !== D.build) { sessionStorage.setItem(KEY + ":y", scrollY); location.reload(); }
    } catch (e) { clearInterval(poll); }
  }, 1500);
}
