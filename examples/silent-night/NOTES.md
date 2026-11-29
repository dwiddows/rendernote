# Silent Night — SATB hymnbook setting

`silent-night.ly` is a four-part (SATB) setting of "Silent Night" by Franz Xaver Gruber, with English words, for building a RenderNote play-along page (`Silent-Night.html`).

## Source and licence

The notes come from the Mutopia Project hymn-tune setting, Mutopia-2008/02/19-1295, typeset by Steve Dunlop: https://www.mutopiaproject.org/ftp/GruberFX/stille_nacht/stille_nacht.ly
The typesetter placed that edition in the public domain; the original file is kept unchanged as `source/stille_nacht-mutopia.ly`.
Mutopia gives its source as www.cyberhymnal.org, "crosschecked against other sources", which it does not name.
The English words are John Freeman Young's translation (1859) of Joseph Mohr's text, stanzas 1–3 as usually printed in hymnals today, and are public domain.
The German words are Joseph Mohr's original (1816), stanzas 1, 2 and 6 as usually sung, also public domain.

## What's in the score

G major, 6/8, 12 bars, dotted quarter = 54.
The notes are written in B♭ as in the Mutopia file, and the score transposes them down a minor third to G, an easier range for most voices.
Four separate staves (Soprano, Alto, Tenor on `treble_8`, Bass), each a "choir aahs" MIDI part so singers can pick their line.
The page switches between English and German words.
In English, all three stanzas are printed under every staff, each following its own voice with `\lyricsto`.
In German, they follow the soprano under every staff; where the English slurs two notes for one syllable and the German has a syllable for each ("hei-li-ge", "trau-te"), `ignoreMelismata` gives each note its own.
The pitches and rhythms are the same as the Mutopia file.
Slurs, added because the Mutopia file has no words, mark where one syllable spans two notes: "Si-" in each "Silent night" (soprano and alto), "vir-" / "stream" / "beams" in bar 5, "peace" / "born" / "birth" across bar 10, and "-ven-" in the last "heavenly" (soprano and alto).
In stanza 3, "dawn" holds over two notes in bar 7 ("With the dawn of redeeming grace"), where stanzas 1 and 2 have a syllable on each note.
The bass B♭ (G in the transposed score) across bar 10 is a tie, as in the ABC source embedded in the Mutopia file (the LilyPond part writes it as a slur).
The MIDI leaves out the lyric tracks, so it has only the four voices.

## Uncertain

The harmony is cyberhymnal's, and the sources it was checked against are not named.
Hymnals differ in where they put the melismas; the slurs here follow common modern English usage.
