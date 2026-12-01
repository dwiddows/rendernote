\version "2.24.0"
\language "english"

% First chorus (0:08-1:03) of RudolfRednoseMandolin.mov, solo mandolin in G.
% Draft transcription: melody on top, lower strings ringing under it.
% Bars to check by ear are listed in TRANSCRIPTION_NOTES.md.

\header {
  title = "Rudolph the Red-Nosed Reindeer for Mandolin"
  subtitle = "Basic arrangement, feel free to add fills"
  composer = "Johnny Marks"
  copyright = "Song © 1949 St. Nicholas Music, Inc."
  tagline = ##f
}

global = {
  \key g \major
  \time 4/4
  \tempo 4 = 146
}

% One opening and one closing bracket around an optional phrase.
openParen = #(define-music-function (note) (ly:music?)
  #{ \once \override Parentheses.stencils =
       #(lambda (grob) (let ((s (parentheses-interface::calc-parenthesis-stencils grob))) (list (car s) point-stencil)))
     \parenthesize #note #})
closeParen = #(define-music-function (note) (ly:music?)
  #{ \once \override Parentheses.stencils =
       #(lambda (grob) (let ((s (parentheses-interface::calc-parenthesis-stencils grob))) (list point-stencil (cadr s))))
     \parenthesize #note #})

chordsPart = \chordmode {
  % A1
  g1 g g d | d:7 d d g |
  % A2
  g1 g g d | d:7 d d:7 g |
  % B
  c1 g d:7 g | a:7 d a:7 d:7 |
  % A3
  g1 g g d | d:7 d d:7 g |
}

% Melody on the A and E strings (stems up).
% Under it, the G and D strings, written as long as they are left to ring (stems down).
% The opening barre: index finger across fret 5 of the D and A strings, open G ringing,
% ring finger up to fret 7 of the A string for "dolph", then back to the open G chord.
% "Reindeer": the open E string alone, then the barre over the open G (0-5-5).

phraseA = {
  d''8\2 e''4\2 d''8\2 b'4\2 g''4\1 | e''4\1 d''2.\2 |
  d''8\2 e''\2 d''\2 e''\2 d''4\2 g''4\1 |
}
ringA = {
  <g\4~ g'\3>2 <g\4 d'\3>2 | s4 <g\4 g'\3>2. |
  <g\4~ g'\3>2. <g\4 d'\3 b'\2>4 |
}
phraseAiii = {
  c''8\2 d''4\2 c''8\2 a'4\2 fs''4\1 | e''4\1 d''2.\2 |
  d''8\2 e''\1 d''\2 e''\1 d''4\2
}
% The bracketed run on the D string is optional.
ringD = { <a\4 d'\3 a'\2>4 \openParen d'8\3 e'\3 fs'\3 e'\3 \closeParen d'4\3 }
% An F sharp on the D string (fret 4) goes with the held D, and is picked again on the next downbeat.
ringAiii = { d'1\3 | d'4\3 fs'2.\3 | }

melody = {
  \global
  % A1: Rudolph the red-nosed reindeer ...
  \phraseA fs''1\1 |
  \break
  \phraseAiii e''4\1 | b'1\2 |
  % A2: All of the other reindeer ...
  \break
  \phraseA fs''1\1 |
  \break
  \phraseAiii a''4\1 | g''1\1 |
  % B: Then one foggy Christmas Eve ...
  \break
  e''4\1 e''\1 g''\1 e''\1 | d''4\2 b'8\2 d''8\2~ d''2\2 |
  c''4\2 e''\1 d''\2 c''8\2 b'8\2~ | b'1\2 |
  \break
  a'4\2 b'\2 d''\2 e''\1 | fs''4\1 fs''8\1 fs''8\1~ fs''2\1 |
  g''4\1 g''\1 fs''\1 e''\1 | d''4\2 c''8\2 a'8\2~ a'2\2 |
  % A3: Then how the reindeer loved him ...
  \break
  \phraseA fs''1\1 |
  \break
  \phraseAiii a''4\1 | g''1\1 \bar "|."
}

ringing = {
  % A1
  \ringA \ringD |
  \ringAiii fs'1\3 | <g\4 d'\3>4 fs'\3 e'\3 d'\3 |
  % A2
  \ringA \ringD |
  \ringAiii fs'2.\3 <d'\3 c''\2>4 | <g\4 d'\3 b'\2>1 |
  % B
  <g\4 e'\3 c''\2>1 | <g\4 d'\3>1 | <a\4 d'\3>1 | <g\4 d'\3>1 |
  <a\4 e'\3>1 | <a\4 d'\3 a'\2>1 | <a\4 e'\3 cs''\2>1 | <a\4 d'\3>1 |
  % A3
  \ringA \ringD |
  \ringAiii fs'2.\3 <d'\3 c''\2>4 | <g\4 d'\3 b'\2>1 |
}

mandolin = <<
  \new Voice { \voiceOne \melody }
  \new Voice { \voiceTwo \ringing }
>>
mandolinTab = <<
  \new TabVoice { \melody }
  \new TabVoice { \ringing }
>>

\score {
  <<
    \new ChordNames \with { \remove "Staff_performer" } \chordsPart   % shown, not played
    \new StaffGroup <<
      \new Staff \with {
        instrumentName = "Mandolin"
        midiInstrument = "acoustic guitar (steel)"
        \omit StringNumber   % the tab shows the strings
      } \mandolin
      \new TabStaff \with {
        stringTunings = #mandolin-tuning
        \remove "Staff_performer"   % the tab shows the same notes; play them once
      } \mandolinTab
    >>
  >>
  \layout { }
  \midi { }
}
