\version "2.24.0"
\language "english"

% JingleBellsMandolin.mov, solo mandolin in D.
% Draft transcription: chorus, verse, chorus, from the first chorus (0:03-0:21),
% the second verse (1:03-1:22) and the third chorus (from about 1:22).
% Melody on the A and E strings, open D and A strings ringing under it.
% Bars to check by ear are listed in TRANSCRIPTION_NOTES.md.

\header {
  title = "Jingle Bells for Mandolin"
  subtitle = "Basic arrangement, feel free to add fills"
  composer = "James Lord Pierpont"
  copyright = "Arrangement © 2026 Dominic Widdows, CC BY 4.0"
  tagline = ##f
}

global = {
  \key d \major
  \time 4/4
  \tempo 4 = 206
}


chorusStartChords = \chordmode {
  d1 d d d | g d a:6 a |
  d1 d d d | g d
}
chorusChords = \chordmode { \chorusStartChords a:7 d | }
chordsPart = \chordmode {
  \chorusChords
  % Verse
  d1 d d g | g a a d |
  d1 d d g | g a a:7 d2 a |
  \chorusStartChords a1:7 g2 a d1 |
}

% Melody on the A and E strings (stems up).
% Under it, the D and A strings, written as long as they are left to ring (stems down).
% D bars: open D and A strings under the E string at fret 2.
% End of the chorus: the lower D shape, 7-4-5-x.
% "Jin-gle all the way": the high A is strummed as open D, open A and the E string at fret 5.
% G bars: open D, A string at fret 2, E string at fret 3.
% Chorus bar 7: A6, 2-2-0-2, with the tune on the E string.
% Chorus bar 15: A7 over A and E in the bass, 2-2-4-5 then 2-2-0-3.
% A bars: in the chorus, the A chord 2-2-0-0, then C# and A on the A and E strings (x-x-4-5);
% in the verse, the A string at fret 4 over the D string at fret 2, with the G string at fret 2 for A in the bass in bar 30;
% bar 31 is the open A under the top-string run 7-5-3-0, and the verse ends on the lower D shape, 7-4-5-x,
% then an accented x-x-4-5 to lead back into the chorus.
% Last line: "one-horse" in half notes over 2-2-4, "o-pen" climbing on G x-5-5-7 and A x-7-7-9, then "sleigh" on the high D chord x-0-9-10.

jingleBells = {
  fs''4\1 fs''\1 fs''2\1 | fs''4\1 fs''\1 fs''2\1 |
}

% Chorus: Jingle bells, jingle bells ...
chorusStart = {
  \jingleBells
  fs''4\1 a''\1 d''4.\2 e''8\1 | fs''1\1 | \break
  g''4\1 g''\1 g''4.\1 g''8\1 | g''4\1 fs''\1 fs''\1 fs''8\1 fs''\1 |
  fs''4\1 e''\1 e''\1 fs''\1 | e''2\1 a''\1 | \break
  \jingleBells
  fs''4\1 a''\1 <d''\2 fs''\1>4. e''8\1 | fs''1\1 | \break
  g''4\1 g''\1 g''4.\1 g''8\1 | g''4\1 fs''\1 fs''\1 fs''8\1 fs''\1 |
}
chorus = { \chorusStart a''4\1 a''\1 g''\1 e''\1 | d''1\2 | }

melody = {
  \global
  \chorus
  % Verse: Dashing through the snow ...
  \section \break
  a'4\2 fs''\1 e''\1 d''\2 | a'2.\2 a'8\2 a'\2 |
  a'4\2 fs''\1 e''\1 d''\2 | b'1\2 |
  \break
  b'4\2 g''\1 fs''\1 e''\1 | cs''1\2 |
  a''4\1 a''\1 g''\1 e''\1 | fs''1\1 |
  \break
  a'4\2 fs''\1 e''\1 d''\2 | a'1\2 |
  a'4\2 fs''\1 e''\1 d''\2 | b'2.\2 b'4\2 |
  \break
  b'4\2 g''\1 fs''\1 e''\1 | a''4\1 a''\1 a''\1 a''\1 |
  b''4\1 a''\1 g''\1 e''\1 | d''2\2 a''4\1-> r4 |
  % Chorus again, ending with "one-horse o-pen" in half notes and a high D chord on "sleigh"
  \section \break
  \chorusStart a''2\1 a''\1 | b''2\1 cs'''\1 | d'''1\1
  \bar "|."
}

chorusStartRing = {
  <d'\3 a'\2>1 | q | d'4\3 <d'\3 a'\2>4 d'2\3 | <d'\3 a'\2>1 |
  <d'\3 b'\2>1 | <d'\3 b'\2>4 <d'\3 a'\2>2. | <a\4 e'\3 a'\2>1 | <a\4 e'\3 a'\2>2 cs''2\2 |
  <d'\3 a'\2>1 | q | d'4\3 <d'\3 a'\2>4 fs'2\3 | <d'\3 a'\2>1 |
  <d'\3 b'\2>1 | <d'\3 b'\2>4 <d'\3 a'\2>2. |
}
chorusRing = { \chorusStartRing <a\4 e'\3 cs''\2>2 <a\4 e'\3 a'\2>2 | <d'\4 fs'\3>1 | }

ringing = {
  \chorusRing
  % Verse
  d'1\3 | d'1\3 | d'1\3 | d'1\3 |
  d'1\3 | e'1\3 | <e'\3 cs''\2>2 <e'\3 a'\2>2 | <d'\3 a'\2>1 |
  d'1\3 | d'1\3 | d'1\3 | d'1\3 |
  d'1\3 | <a\4 e'\3 cs''\2>1 | a'4\2 s2. | <d'\4 fs'\3>2 cs''4\2 s4 |
  \chorusStartRing <a\4 e'\3 cs''\2>1 | <g'\3 d''\2>2 <a'\3 e''\2>2 | <d'\3 fs''\2>1 |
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
