\version "2.24.0"
\language "english"

% Silent Night (Franz Xaver Gruber), four-part hymnbook setting for SATB.
% Notes from the Mutopia Project edition, Mutopia-2008/02/19-1295,
% typeset by Steve Dunlop from www.cyberhymnal.org and placed in the public domain:
% https://www.mutopiaproject.org/ftp/GruberFX/stille_nacht/stille_nacht.ly
% (original kept unchanged in source/stille_nacht-mutopia.ly).
% English words by John Freeman Young (1859), also public domain.
% Written in B-flat as in the source, and sung in G (down a minor third), an easier range for most voices.

\header {
  title = "Silent Night"
  subtitle = "Hymnbook setting for SATB"
  composer = "Franz Xaver Gruber"
  poet = "Joseph Mohr, tr. John Freeman Young"
  copyright = "Public domain, from the Mutopia Project"
  tagline = ##f
}

global = {
  \key bf \major
  \time 6/8
  \tempo 4. = 54
}

soprano = {
  \global
  f'8.( g'16) f'8 d'4. | f'8.( g'16) f'8 d'4. | c''4 c''8 a'4. | bf'4 bf'8 f'4. | \break
  g'4 g'8 bf'8.( a'16) g'8 | f'8. g'16 f'8 d'4. | g'4 g'8 bf'8. a'16 g'8 | f'8. g'16 f'8 d'4. | \break
  c''4 c''8 ef''8. c''16 a'8 | bf'4.( d''4.) | bf'8. f'16 d'8 f'8.( ef'16) c'8 | bf2. \bar "|."
}

alto = {
  \global
  d'8.( ef'16) d'8 bf4. | d'8.( ef'16) d'8 bf4. | ef'4 ef'8 c'4. | d'4 d'8 d'4. |
  ef'4 ef'8 g'8.( f'16) ef'8 | d'8. ef'16 d'8 bf4. | ef'4 ef'8 g'8. f'16 ef'8 | d'8. ef'16 d'8 bf4. |
  ef'4 ef'8 a'8. ef'16 c'8 | d'4.( f'4.) | d'8. f'16 bf8 d'8.( c'16) a8 | bf2. \bar "|."
}

tenor = {
  \global
  bf4 bf8 f4. | bf4 bf8 f4. | a4 a8 f4. | f4 f8 bf4. |
  bf4 bf8 g8.( a16) bf8 | bf8. bf16 bf8 f4. | bf4 bf8 g8. a16 bf8 | bf8. bf16 bf8 f4. |
  a4 a8 c'8. a16 f8 | f4.( bf4.) | bf4 f8 f8. f16 ef8 | d2. \bar "|."
}

bass = {
  \global
  bf,4 bf,8 bf,4. | bf,4 bf,8 bf,4. | f4 f8 f4. | bf,4 bf,8 bf,4. |
  ef4 ef8 ef8.( ef16) ef8 | bf,8. bf,16 bf,8 bf,4. | ef4 ef8 ef8. ef16 ef8 | bf,8. bf,16 bf,8 bf,4. |
  f4 f8 f8. f16 f8 | bf,2~ bf,4 | f4 f8 f,8. f,16 f,8 | bf,2. \bar "|."
}

% The English words: each voice carries the same syllables; slurs in the music mark the melismas.
verseOne = \lyricmode {
  \set stanza = "1."
  Si -- lent night, ho -- ly night,
  All is calm, all is bright
  Round yon vir -- gin mo -- ther and Child.
  Ho -- ly In -- fant so ten -- der and mild,
  Sleep in hea -- ven -- ly peace, __
  Sleep in hea -- ven -- ly peace.
}

verseTwo = \lyricmode {
  \set stanza = "2."
  Si -- lent night, ho -- ly night!
  Shep -- herds quake at the sight;
  Glo -- ries stream from hea -- ven a -- far,
  Hea -- ven -- ly hosts sing Al -- le -- lu -- ia!
  Christ the Sa -- viour is born! __
  Christ the Sa -- viour is born!
}

verseThree = \lyricmode {
  \set stanza = "3."
  Si -- lent night, ho -- ly night,
  Son of God, love's pure light;
  Ra -- diant beams from Thy ho -- ly face
  With the dawn __ _ of re -- deem -- ing grace,
  Je -- sus, Lord, at Thy birth, __
  Je -- sus, Lord, at Thy birth.
}

% The original German words (Joseph Mohr, 1816), stanzas 1, 2 and 6 as usually sung, public domain.
% They follow the soprano under every staff. Where the English slurs two notes for one
% syllable and the German has a syllable for each, ignoreMelismata gives each note its own.
verseOneDe = \lyricmode {
  \set stanza = "1."
  Stil -- le Nacht, \set ignoreMelismata = ##t hei -- li -- ge \unset ignoreMelismata Nacht!
  Al -- les schläft, ein -- sam wacht
  nur das \set ignoreMelismata = ##t trau -- te \unset ignoreMelismata hoch -- hei -- li -- ge Paar.
  Hol -- der Kna -- be im lo -- cki -- gen Haar,
  schlaf in himm -- li -- scher Ruh, __
  schlaf in himm -- li -- scher Ruh!
}

verseTwoDe = \lyricmode {
  \set stanza = "2."
  Stil -- le Nacht, \set ignoreMelismata = ##t hei -- li -- ge \unset ignoreMelismata Nacht!
  Hir -- ten erst kund -- ge -- macht,
  durch der En -- gel Hal -- le -- lu -- ja
  tönt es laut __ _ von fern __ _ und nah:
  Christ, der Ret -- ter, ist da! __
  Christ, der Ret -- ter, ist da!
}

verseThreeDe = \lyricmode {
  \set stanza = "3."
  Stil -- le Nacht, \set ignoreMelismata = ##t hei -- li -- ge \unset ignoreMelismata Nacht!
  Got -- tes Sohn, o wie lacht
  Lieb aus dei -- nem gött -- li -- chen Mund,
  da uns schlägt __ _ die ret -- ten -- de Stund,
  Christ, in dei -- ner Ge -- burt! __
  Christ, in dei -- ner Ge -- burt!
}

% The words in each language are tagged, so RenderNote engraves one language at a time.
rendernoteLanguages = "en:English de:Deutsch"

% The page opens in Ribbons, each part a coloured ribbon over the score.
rendernoteRibbons = ##t

\score {
  <<
    \new ChoirStaff <<
      \new Staff \with { instrumentName = "Soprano"  midiInstrument = "choir aahs" }
        \new Voice = "soprano" \transpose bf g \soprano
      \tag #'en \new Lyrics \lyricsto "soprano" \verseOne
      \tag #'en \new Lyrics \lyricsto "soprano" \verseTwo
      \tag #'en \new Lyrics \lyricsto "soprano" \verseThree
      \tag #'de \new Lyrics \lyricsto "soprano" \verseOneDe
      \tag #'de \new Lyrics \lyricsto "soprano" \verseTwoDe
      \tag #'de \new Lyrics \lyricsto "soprano" \verseThreeDe

      \new Staff \with { instrumentName = "Alto"  midiInstrument = "choir aahs" }
        \new Voice = "alto" \transpose bf g \alto
      \tag #'en \new Lyrics \lyricsto "alto" \verseOne
      \tag #'en \new Lyrics \lyricsto "alto" \verseTwo
      \tag #'en \new Lyrics \lyricsto "alto" \verseThree
      \tag #'de \new Lyrics \lyricsto "soprano" \verseOneDe
      \tag #'de \new Lyrics \lyricsto "soprano" \verseTwoDe
      \tag #'de \new Lyrics \lyricsto "soprano" \verseThreeDe

      \new Staff \with { instrumentName = "Tenor"  midiInstrument = "choir aahs" }
        \new Voice = "tenor" { \clef "treble_8" \transpose bf g \tenor }
      \tag #'en \new Lyrics \lyricsto "tenor" \verseOne
      \tag #'en \new Lyrics \lyricsto "tenor" \verseTwo
      \tag #'en \new Lyrics \lyricsto "tenor" \verseThree
      \tag #'de \new Lyrics \lyricsto "soprano" \verseOneDe
      \tag #'de \new Lyrics \lyricsto "soprano" \verseTwoDe
      \tag #'de \new Lyrics \lyricsto "soprano" \verseThreeDe

      \new Staff \with { instrumentName = "Bass"  midiInstrument = "choir aahs" }
        \new Voice = "bass" { \clef bass \transpose bf g \bass }
      \tag #'en \new Lyrics \lyricsto "bass" \verseOne
      \tag #'en \new Lyrics \lyricsto "bass" \verseTwo
      \tag #'en \new Lyrics \lyricsto "bass" \verseThree
      \tag #'de \new Lyrics \lyricsto "soprano" \verseOneDe
      \tag #'de \new Lyrics \lyricsto "soprano" \verseTwoDe
      \tag #'de \new Lyrics \lyricsto "soprano" \verseThreeDe
    >>
  >>
  \layout { }
  \midi { \context { \Lyrics \remove "Lyric_performer" } }   % words are for the page; keeps MIDI to four tracks
}
