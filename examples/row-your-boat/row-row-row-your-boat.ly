\version "2.24.0"
\language "english"

% Row, Row, Row Your Boat: the traditional round for four voices.
% Words first published 1852; the tune as published by Eliphalet Oram Lyte in 1881. Public domain.
% Each voice sings the tune twice, coming in two bars after the one before, and stops when it has finished.
% Any voice can sing any line: they all sing the same notes.

\header {
  title = "Row, Row, Row Your Boat"
  subtitle = "Round for four voices"
  composer = "Traditional (published by E. O. Lyte, 1881)"
  copyright = "Public domain"
  tagline = ##f
}

global = {
  \key c \major
  \time 6/8
  \tempo 4. = 80
}

tune = {
  c'4. c'4. | c'4 d'8 e'4. | e'4 d'8 e'4 f'8 | g'2. |
  c''8 c'' c'' g' g' g' | e' e' e' c' c' c' | g'4 f'8 e'4 d'8 | c'2. |
}

words = \lyricmode {
  Row, row, row your boat,
  gent -- ly down the stream.
  Mer -- ri -- ly, mer -- ri -- ly, mer -- ri -- ly, mer -- ri -- ly,
  life is but a dream.
}

voiceOne = {
  \global
  
  \tune \tune
  R2.*6 |
  \bar "|."
}
voiceTwo = {
  \global
  R2.*2 |
  \tune \tune
  R2.*4 |
  \bar "|."
}
voiceThree = {
  \global
  R2.*4 |
  \tune \tune
  R2.*2 |
  \bar "|."
}
voiceFour = {
  \global
  R2.*6 |
  \tune \tune
  
  \bar "|."
}

% The page opens in Ribbons, each part a coloured ribbon over the score.
rendernoteRibbons = ##t

\score {
  <<
    \new Staff \with { instrumentName = "Voice 1"  midiInstrument = "choir aahs" }
      \new Voice = "v1" \voiceOne
    \new Lyrics \lyricsto "v1" { \words \words }
    \new Staff \with { instrumentName = "Voice 2"  midiInstrument = "choir aahs" }
      \new Voice = "v2" \voiceTwo
    \new Lyrics \lyricsto "v2" { \words \words }
    \new Staff \with { instrumentName = "Voice 3"  midiInstrument = "choir aahs" }
      \new Voice = "v3" \voiceThree
    \new Lyrics \lyricsto "v3" { \words \words }
    \new Staff \with { instrumentName = "Voice 4"  midiInstrument = "choir aahs" }
      \new Voice = "v4" \voiceFour
    \new Lyrics \lyricsto "v4" { \words \words }
  >>
  \layout { }
  \midi { }
}
