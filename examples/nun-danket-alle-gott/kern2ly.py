"""Turn one of Craig Sapp's Bach chorales (Humdrum **kern, four voices) into a LilyPond score for RenderNote.

    python3 kern2ly.py bach-370-chorales/kern/chor032.krn [words-file ...] > nun-danket-alle-gott.ly

Each voice gets its own staff, so each is its own part on the RenderNote page.
Repeated sections are written out in full, following the file's expansion list (*>[A,A,B]).
A words file holds the stanzas in LilyPond lyric syntax, one per paragraph, set to the soprano's
notes and printed under every staff; a "% poet: ..." line in it names the poet.
With words in more than one language, each file has a "% language: code Label" line (de Deutsch);
each language's words are tagged with its code, and RenderNote makes a switch between them.
"""
import re, sys

LICENCE = "Digital edition (C) 2009 Craig Stuart Sapp, CC BY-NC-SA 4.0"
SOURCE = "https://github.com/craigsapp/bach-370-chorales"
VOICES = ["Soprano", "Alto", "Tenor", "Bass"]
TEMPO = 72          # quarter notes a minute
HOLD = 1.6          # a quarter-note fermata lasts this many times its written length in playback
CLEFS = {"Soprano": "treble", "Alto": "treble", "Tenor": '"treble_8"', "Bass": "bass"}


def pitch(token):
    """**kern pitch to LilyPond (english names): c = middle C = c', cc = c'', C = c, CC = c,"""
    m = re.search(r"([a-gA-G])\1*", token)
    letters = m.group(0)
    acc = re.search(r"(#+|-+|n)", token)
    acc = "" if not acc or acc.group(0) == "n" else ("s" * len(acc.group(0)) if acc.group(0)[0] == "#" else "f" * len(acc.group(0)))
    name = letters[0].lower() + acc
    n = len(letters)
    return name + ("'" * n if letters[0].islower() else "," * (n - 1))


def length(token):
    """A token's length in whole notes: "4." is 3/8."""
    m = re.match(r"(\d+)(\.*)", token)
    return (1 / int(m.group(1))) * (2 - 0.5 ** len(m.group(2)))


def durations(whole):
    """A length in whole notes as LilyPond durations, tied if one won't do: 0.75 -> ["2."]."""
    out = []
    for d in (1, 2, 4, 8, 16, 32):
        for dots in (2, 1, 0):
            v = (1 / d) * (2 - 0.5 ** dots)
            while whole >= v - 1e-9:
                out.append(str(d) + "." * dots)
                whole -= v
    return out


def note(token):
    """One **kern note or rest token: {pitch or None, length, tie, fermata}."""
    return {"pitch": None if "r" in token else pitch(token), "length": length(token),
            "tie": "[" in token or "_" in token, "fermata": ";" in token}


def render(n):
    if n == "|":
        return "|"
    durs = durations(n["length"])
    if n["pitch"] is None:
        return " ".join("r" + d for d in durs)
    out = "~ ".join(n["pitch"] + d for d in durs)
    if n["tie"]:
        out += "~"
    if n["fermata"]:
        out += "\\fermata"
    return out


def hold_fermatas(voice):
    """Rests straight after a fermata are the breath at the end of a line: hold the note through them."""
    out = []
    for n in voice:
        if n != "|" and n["pitch"] is None and out and out[-1] != "|" and out[-1]["fermata"]:
            out[-1] = dict(out[-1], length=out[-1]["length"] + n["length"])
        else:
            out.append(n)
    return out


def read(path):
    lines = open(path).read().splitlines()
    meta = {m.group(1): m.group(2) for m in (re.match(r"!!!(\w+)(?:@@\w+)?:\s*(.*)", l) for l in lines) if m}
    sections, label, order, key, meter = {}, "", None, None, None
    spines = None
    for l in lines:
        if not l or l.startswith("!"):
            continue
        cols = l.split("\t")
        if l.startswith("**"):
            spines = cols
            continue
        if cols[0].startswith("*>["):
            order = cols[0][3:-1].split(",")
            continue
        if cols[0].startswith("*>") and not cols[0].startswith("*>norep"):
            label = cols[0][2:]
            continue
        if cols[0].startswith("*k["):
            key = cols[0]
        if re.match(r"\*[a-gA-G][#-]?:", cols[0]):
            tonic = cols[0][1:-1]
            key = ("minor" if tonic.islower() else "major", tonic.lower().replace("#", "s").replace("-", "f"))
        if cols[0].startswith("*M") and cols[0][2:3].isdigit():
            meter = cols[0][2:]
        if l.startswith("*"):
            continue
        parts = sections.setdefault(label, [[] for _ in cols])
        for i, tok in enumerate(cols):
            if tok.startswith("="):
                if not tok.startswith("=="):
                    parts[i].append("|")
            elif tok != ".":
                parts[i].append(note(tok))
    order = order or list(sections)
    # a section ends on a bar line only where the bar is full; a repeat that ends mid-bar runs on into the next section
    for parts in sections.values():
        for p in parts:
            while p and p[-1] == "|":
                p.pop()
    # **kern lists the voices bass first; reverse to soprano first
    voices = [hold_fermatas([t for s in order for t in sections[s][i]] + ["|"]) for i in range(4)][::-1]
    return meta, key, meter, voices


def partial(voice, meter):
    """The pickup before the first bar line, as a LilyPond \\partial duration, or None."""
    beats = 0
    num, den = map(int, meter.split("/"))
    for t in voice:
        if t == "|":
            break
        beats += t["length"]
    full = num / den
    return None if beats == 0 or abs(beats - full) < 1e-9 else beats


STANZAS = ["stanzaOne", "stanzaTwo", "stanzaThree", "stanzaFour", "stanzaFive", "stanzaSix"]


def words(path):
    """The poet, the language (code, label) and the stanzas from a words file."""
    text = open(path).read()
    poet = re.search(r"^%\s*poet:\s*(.*)$", text, re.M)
    lang = re.search(r"^%\s*language:\s*(\S+)\s+(.*)$", text, re.M)
    body = "\n".join(l for l in text.splitlines() if not l.startswith("%"))
    return ((poet.group(1).strip() if poet else None), (lang.groups() if lang else (None, None)),
            [p.strip() for p in re.split(r"\n\s*\n", body) if p.strip()])


def main(path, *words_paths):
    meta, (mode, tonic), meter, voices = read(path)
    texts = [words(p) for p in words_paths]
    tagged = len(texts) > 1
    poet = next((t[0] for t in texts if t[0]), None)
    title = meta.get("OTL", "Chorale")
    bwv = meta.get("SCT", "")
    pick = partial(voices[0], meter)
    pick_ly = ""
    if pick:
        for d in (1, 2, 4, 8, 16):
            if abs(pick - 1 / d) < 1e-9: pick_ly = f"\\partial {d} "
            if abs(pick - 1.5 / d) < 1e-9: pick_ly = f"\\partial {d}. "
    out = [f'\\version "2.24.0"', '\\language "english"', "",
           f"% {title}, {bwv}: J. S. Bach's four-part chorale, one staff per voice.",
           f"% Made with kern2ly.py from {SOURCE} ({meta.get('!!!SEGMENT', path.split('/')[-1])}).",
           f"% {LICENCE}; this score carries the same licence.", "",
           "\\header {", f'  title = "{title}"', f'  subtitle = "{bwv}"',
           '  composer = "Johann Sebastian Bach"', *([f'  poet = "{poet}"'] if poet else []), f'  copyright = "{LICENCE}"', "  tagline = ##f", "}", "",
           f"global = {{ \\key {tonic} \\{mode} \\time {meter} \\tempo 4 = {TEMPO} }}", "",
           "% Playback holds each quarter-note fermata: the tempo slows for the held note and comes back after it.",
           "% The tempo marks are hidden, so the printed score is unchanged.",
           f"holdOn = {{ \\once \\omit Score.MetronomeMark \\tempo 4 = {round(TEMPO / HOLD)} }}",
           f"holdOff = {{ \\once \\omit Score.MetronomeMark \\tempo 4 = {TEMPO} }}", ""]
    for name, notes in zip(VOICES, voices):
        body, line = [], []
        for t in notes[:-1]:
            # tempo is for the whole score, so one voice sets it; only short fermatas need holding,
            # since the longer ones already include the breath at the end of the line
            held = name == "Soprano" and t != "|" and t["fermata"] and t["length"] <= 0.25 + 1e-9
            line.append(("\\holdOn " if held else "") + render(t) + (" \\holdOff" if held else ""))
            if t == "|" and len(line) > 12:
                body.append("  " + " ".join(line)); line = []
        if line: body.append("  " + " ".join(line))
        out += [f"{name.lower()} = {{", f"  \\global {pick_ly}", *body, '  \\bar "|."', "}", ""]
    out += ["% The page opens in Ribbons, each part a coloured ribbon over the score.", "rendernoteRibbons = ##t", ""]
    if tagged:
        out += ["% The words in each language, tagged so RenderNote engraves one language at a time.",
                'rendernoteLanguages = "' + " ".join(f"{c}:{label}" for _, (c, label), _ in texts) + '"', ""]
    lyrics = []           # (variable, language code)
    for _, (code, _), stanzas in texts:
        suffix = code.capitalize() if tagged else ""
        for i, stanza in enumerate(stanzas):
            out += [f"{STANZAS[i]}{suffix} = \\lyricmode {{", f'  \\set stanza = "{i + 1}."',
                    *("  " + l for l in stanza.splitlines()), "}", ""]
            lyrics.append((STANZAS[i] + suffix, code if tagged else None))
    out += ["\\score {", "  <<"]
    for name in VOICES:
        # the words follow the soprano's rhythm under every staff, as in a hymnbook
        out.append(f'    \\new Staff \\with {{ instrumentName = "{name}" midiInstrument = "choir aahs" }} '
                   f'\\new Voice = "{name.lower()}" {{ \\clef {CLEFS[name]} \\{name.lower()} }}')
        out += [("    " + (f"\\tag #'{code} " if code else "") + f'\\new Lyrics \\lyricsto "soprano" \\{var}') for var, code in lyrics]
    out += ["  >>", "  \\layout { }", "  \\midi { }", "}", ""]
    return "\n".join(out)


if __name__ == "__main__":
    print(main(*sys.argv[1:]))
