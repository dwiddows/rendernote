\version "2.24.0"
\language "english"

% Sumer is icumen in (the Reading Rota), anonymous English round of the mid-13th century,
% from British Library Harley MS 978, f. 11v. Music and words are public domain.
% Written in F as in modern transcriptions of the manuscript, and sung in C (down a fourth).
% Four voices sing the round, each entering one bar after the last, and two more sing the pes,
% a two-bar ground, underneath.

\header {
  title = "Sumer is icumen in"
  subtitle = "Round for four voices with a two-part ground"
  composer = "Anonymous, 13th century"
  copyright = "Public domain"
  tagline = ##f
}

global = {
  \key f \major
  \time 12/8
  \tempo 4. = 80
}

tune = {
  f''4 e''8 d''4 e''8 f''4 f''8 e''8( d'' c'') | a'4 a'8 bf'4 g'8 a'4. r4. |
  f'4 a'8 g'4 bf'8 a'4 a'8 g'4 f'8 | a'4 c''8 d''4 d''8 c''4. r4. |
  f''4. d''4. f''4. r4. | c''4 a'8 bf'4 g'8 a'4 c''8 bf'4 a'8 |
  f'4 a'8 g'4 e'8 f'4. r4. | a'4 a'8 g'4 bf'8 c''4 c''8 d''4 e''8 |
  f''4 e''8 d''4 e''8 f''4. r4. | c''4. d''4. c''4. bf'4( a'8) |
  f'4 a'8 bf'4 g'8 a'4. bf'4 c''8 | a'4 c''8 g'4 e'8 f'4. r4. |
}

% Each voice sings the tune twice; the round ends as each voice finishes in turn.
voiceOne   = { \global \repeat unfold 2 \tune R1.*3 \bar "|." }
voiceTwo   = { \global R1.   \repeat unfold 2 \tune R1.*2 \bar "|." }
voiceThree = { \global R1.*2 \repeat unfold 2 \tune R1.   \bar "|." }
voiceFour  = { \global R1.*3 \repeat unfold 2 \tune       \bar "|." }

% The pes: two bars, sung over and over (Pes II is Pes I with its bars swapped).
% The last time round, each holds its final note so the piece ends on a chord.
pesOne = {
  \global
  \repeat unfold 13 { f'4. g'4. f'4. g'4( a'8) | c''4. bf'4. c''4. r4. | }
  f'4. g'4. f'2. \bar "|."
}
pesTwo = {
  \global
  \repeat unfold 13 { c''4. bf'4. c''4. r4. | f'4. g'4. f'4. g'4( a'8) | }
  c''4. bf'4. c''2. \bar "|."
}

% Middle English words as in the manuscript, with u written v where it is a consonant
% (calve, verteþ, naver) and "wde" written "wu-de", as it is sung.
words = \lyricmode {
  Su -- mer is i -- cu -- men in, __
  Lhu -- de sing cuc -- cu!
  Gro -- weþ sed and blo -- weþ med and
  springþ þe wu -- de nu.
  Sing cuc -- cu!
  A -- we ble -- teþ af -- ter lomb, lhouþ
  af -- ter cal -- ve cu,
  Bul -- luc ster -- teþ, buc -- ke ver -- teþ,
  mu -- rie sing cuc -- cu!
  Cuc -- cu, cuc -- cu, __
  Wel sin -- ges þu cuc -- cu, ne
  swik þu na -- ver nu.
}

pesOneWords = \lyricmode {
  \repeat unfold 14 { Sing cuc -- cu nu, __ Sing cuc -- cu. }
}
pesTwoWords = \lyricmode {
  \repeat unfold 14 { Sing cuc -- cu, Sing cuc -- cu nu. __ }
}

% The page opens in Ribbons, each part a coloured ribbon over the score;
% the pes are drawn in grey to white, under the coloured voices of the round.
rendernoteRibbons = ##t
rendernoteGrey = "Pes I, Pes II"

\score {
  <<
    \new ChoirStaff <<
      \new Staff \with { instrumentName = "Voice 1"  midiInstrument = "choir aahs" }
        \new Voice = "one" \transpose f c \voiceOne
      \new Lyrics \lyricsto "one" { \words \words }

      \new Staff \with { instrumentName = "Voice 2"  midiInstrument = "choir aahs" }
        \new Voice = "two" \transpose f c \voiceTwo
      \new Lyrics \lyricsto "two" { \words \words }

      \new Staff \with { instrumentName = "Voice 3"  midiInstrument = "choir aahs" }
        \new Voice = "three" \transpose f c \voiceThree
      \new Lyrics \lyricsto "three" { \words \words }

      \new Staff \with { instrumentName = "Voice 4"  midiInstrument = "choir aahs" }
        \new Voice = "four" \transpose f c \voiceFour
      \new Lyrics \lyricsto "four" { \words \words }

      \new Staff \with { instrumentName = "Pes I"  midiInstrument = "choir aahs" }
        \new Voice = "pesone" \transpose f c \pesOne
      \new Lyrics \lyricsto "pesone" \pesOneWords

      \new Staff \with { instrumentName = "Pes II"  midiInstrument = "choir aahs" }
        \new Voice = "pestwo" \transpose f c \pesTwo
      \new Lyrics \lyricsto "pestwo" \pesTwoWords
    >>
  >>
  \layout { }
  \midi { \context { \Lyrics \remove "Lyric_performer" } }   % words are for the page; keeps MIDI to six tracks
}
