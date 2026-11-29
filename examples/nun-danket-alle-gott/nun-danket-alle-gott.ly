\version "2.24.0"
\language "english"

% Nun danket alle Gott, BWV 386: J. S. Bach's four-part chorale, one staff per voice.
% Made with kern2ly.py from https://github.com/craigsapp/bach-370-chorales (chor032.krn).
% Digital edition (C) 2009 Craig Stuart Sapp, CC BY-NC-SA 4.0; this score carries the same licence.

\header {
  title = "Nun danket alle Gott"
  subtitle = "BWV 386"
  composer = "Johann Sebastian Bach"
  poet = "Martin Rinckart, English tr. Catherine Winkworth"
  copyright = "Digital edition (C) 2009 Craig Stuart Sapp, CC BY-NC-SA 4.0"
  tagline = ##f
}

global = { \key a \major \time 4/4 \tempo 4 = 72 }

% Playback holds each quarter-note fermata: the tempo slows for the held note and comes back after it.
% The tempo marks are hidden, so the printed score is unchanged.
holdOn = { \once \omit Score.MetronomeMark \tempo 4 = 45 }
holdOff = { \once \omit Score.MetronomeMark \tempo 4 = 72 }

soprano = {
  \global \partial 4 
  e''4 | e''4 e''4 fs''4 fs''4 | e''2.\fermata cs''4 | d''4 cs''4 b'4 cs''8 d''8 |
  b'2 \holdOn a'4\fermata \holdOff e''4 | e''4 e''4 fs''4 fs''4 | e''2.\fermata cs''4 | d''4 cs''4 b'4 cs''8 d''8 |
  b'2 \holdOn a'4\fermata \holdOff b'4 | b'4 b'4 cs''4 cs''4 | b'2.\fermata b'4 | cs''8 ds''8 e''4 e''4 ds''4 |
  e''2.\fermata e''4 | fs''4 e''4 d''4 cs''4 | d''2.\fermata cs''4 | b'4 cs''8 d''8 b'4. a'8 |
  a'2.\fermata
  \bar "|."
}

alto = {
  \global \partial 4 
  a'4 | a'4 a'4 a'4 a'4 | a'2.\fermata a'4 | b'4 a'4 gs'4 a'4 |
  a'8 fs'8 gs'4 e'4\fermata a'4 | a'4 a'4 a'4 a'4 | a'2.\fermata a'4 |
  b'4 a'4 gs'4 a'4 | a'8 fs'8 gs'4 e'4\fermata gs'8 fs'8 | e'4 e'4 e'4 e'4 |
  e'2.\fermata gs'4 | a'4 gs'4 fs'4 fs'4 | gs'2.\fermata a'4 | a'8 b'8 cs''4 cs''8 b'8 b'8 as'8 |
  b'2.\fermata a'4 | gs'4 a'4 a'4 gs'4 | e'2.\fermata
  \bar "|."
}

tenor = {
  \global \partial 4 
  cs'4 | cs'4 cs'4 d'4 d'4 | cs'2.\fermata fs'4 | e'4 e'4 e'4 e'4 |
  e'8 d'16 cs'16 d'4 cs'4\fermata cs'4 | cs'4 cs'4 d'4 d'4 | cs'2.\fermata fs'4 |
  e'4 e'4 e'4 e'4 | e'8 d'16 cs'16 d'4 cs'4\fermata b8 a8 |
  gs8 a8 b4. a16 gs16 a4 | gs2.\fermata e'4 | e'4 e'8 b8 cs'4 b4 |
  b2.\fermata cs'4 | d'4 cs'4 fs'4 g'8 fs'8 | fs'2.\fermata e'4 | e'4 e'8 fs'8 fs'8 d'8 b8 e'8 |
  cs'2.\fermata
  \bar "|."
}

bass = {
  \global \partial 4 
  a,4 | a8 b8 cs'8 a8 d8 e8 fs8 d8 | a2.\fermata a4 |
  gs4 a4 e8 d8 cs8 a,8 | e2 a,4\fermata a,4 | a8 b8 cs'8 a8 d8 e8 fs8 d8 |
  a2.\fermata a4 | gs4 a4 e8 d8 cs8 a,8 | e2 a,4\fermata e4 |
  e8 fs8 gs8 e8 a,8 b,8 cs8 a,8 | e,2.\fermata e4 | a8 b8 cs'8 gs8 a8 fs8 b8 b,8 |
  e2.\fermata a4 | d'8 cs'8 b8 as8 b8 d8 e8 fs8 | b,2.\fermata cs8 d8 |
  e4 a8 fs8 d8 b,8 e8 e,8 | a,2.\fermata
  \bar "|."
}

% The page opens in Ribbons, each part a coloured ribbon over the score.
rendernoteRibbons = ##t

% The words in each language, tagged so RenderNote engraves one language at a time.
rendernoteLanguages = "en:English de:Deutsch"

stanzaOneEn = \lyricmode {
  \set stanza = "1."
  Now thank we all our God,
  with heart and hands and __ _ voi -- ces,
  who won -- drous things hath done,
  in whom his world re -- _ joi -- ces;
  who from our mo -- thers' arms
  hath blessed __ _ us on our way
  with count -- less gifts of love,
  and still is __ _ ours to -- day.
}

stanzaTwoEn = \lyricmode {
  \set stanza = "2."
  O may this boun -- teous God
  through all our life be __ _ near us,
  with e -- ver joy -- ful hearts
  and bless -- ed peace to __ _ cheer us;
  and keep us in his grace,
  and guide __ _ us when per -- plexed,
  and free us from all ills
  in this world __ _ and the next.
}

stanzaThreeEn = \lyricmode {
  \set stanza = "3."
  All praise and thanks to God
  the Fa -- ther now be __ _ gi -- ven,
  the Son, and him who reigns
  with them in high -- est __ _ hea -- ven,
  the one e -- ter -- nal God,
  whom earth __ _ and heav'n a -- dore;
  for thus it was, is now,
  and shall be __ _ ev -- er -- more.
}

stanzaOneDe = \lyricmode {
  \set stanza = "1."
  Nun dan -- ket al -- le Gott
  mit Her -- zen, Mund und __ _ Hän -- den,
  der gro -- ße Din -- ge tut
  an uns und al -- len __ _ En -- den,
  der uns von Mut -- ter -- leib
  und Kin -- _ des -- bei -- nen an
  un -- zäh -- lig viel zu gut
  bis hie -- her __ _ hat ge -- tan.
}

stanzaTwoDe = \lyricmode {
  \set stanza = "2."
  Der e -- wig rei -- che Gott
  woll uns bei un -- serm __ _ Le -- ben
  ein im -- mer fröh -- lich Herz
  und ed -- len Frie -- den __ _ ge -- ben
  und uns in sei -- ner Gnad
  er -- hal -- _ ten fort und fort
  und uns aus al -- ler Not
  er -- lö -- sen __ _ hier und dort.
}

stanzaThreeDe = \lyricmode {
  \set stanza = "3."
  Lob, Ehr und Preis sei Gott,
  dem Va -- ter und dem __ _ Soh -- ne
  und Gott dem Heil -- gen Geist
  im höch -- sten Him -- mels -- _ thro -- ne,
  ihm, dem drei -- ein -- gen Gott,
  wie es __ _ im An -- fang war
  und ist und blei -- ben wird
  so jetzt und __ _ im -- mer -- dar.
}

\score {
  <<
    \new Staff \with { instrumentName = "Soprano" midiInstrument = "choir aahs" } \new Voice = "soprano" { \clef treble \soprano }
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaOneEn
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaTwoEn
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaThreeEn
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaOneDe
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaTwoDe
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaThreeDe
    \new Staff \with { instrumentName = "Alto" midiInstrument = "choir aahs" } \new Voice = "alto" { \clef treble \alto }
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaOneEn
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaTwoEn
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaThreeEn
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaOneDe
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaTwoDe
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaThreeDe
    \new Staff \with { instrumentName = "Tenor" midiInstrument = "choir aahs" } \new Voice = "tenor" { \clef "treble_8" \tenor }
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaOneEn
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaTwoEn
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaThreeEn
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaOneDe
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaTwoDe
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaThreeDe
    \new Staff \with { instrumentName = "Bass" midiInstrument = "choir aahs" } \new Voice = "bass" { \clef bass \bass }
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaOneEn
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaTwoEn
    \tag #'en \new Lyrics \lyricsto "soprano" \stanzaThreeEn
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaOneDe
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaTwoDe
    \tag #'de \new Lyrics \lyricsto "soprano" \stanzaThreeDe
  >>
  \layout { }
  \midi { }
}

