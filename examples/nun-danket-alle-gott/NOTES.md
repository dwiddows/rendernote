# Bach chorale: Nun danket alle Gott

J. S. Bach's four-part chorale BWV 386, one staff per voice (Soprano, Alto, Tenor, Bass), with words in English and German, as a RenderNote play-along page.
`kern2ly.py` makes a score like this one from any of the 370 chorales.

## Source and licence

The notes come from Craig Sapp's digital edition of the 370 chorales in Humdrum **kern format: https://github.com/craigsapp/bach-370-chorales.
That edition is © 2009 Craig Stuart Sapp under CC BY-NC-SA 4.0 (https://creativecommons.org/licenses/by-nc-sa/4.0).
The scores and pages made from it carry the same licence, and each score credits the edition in its header.
The chorales have no words in this edition.
The words come from public-domain hymn texts, one file per chorale and language (`nun-danket-alle-gott.words` in English, `nun-danket-alle-gott.de.words` in German), with the source named in each file.

## Making a score

```
git clone https://github.com/craigsapp/bach-370-chorales
python3 kern2ly.py bach-370-chorales/kern/chor032.krn nun-danket-alle-gott.words nun-danket-alle-gott.de.words > nun-danket-alle-gott.ly
rendernote nun-danket-alle-gott.ly
```

`kern2ly.py` writes the repeated sections out in full, following each file's expansion list (for most chorales, the first section twice, then the second).
The rest after each fermata, the breath at the end of a line, is folded into the held note, so each line ends on one long note.
The words file holds the stanzas in LilyPond lyric syntax, one per paragraph; they are set to the soprano's notes and printed under every staff, as in a hymnbook.
With more than one words file, each has a `% language: code Label` line, the words are tagged by language, and the page gets a switch between them; the first file's language is shown first.
In playback, quarter-note fermatas are held about 1.6 times as long, with hidden tempo changes; the longer fermata notes already include the breath and play as written.

## This chorale

`nun-danket-alle-gott.ly`: Nun danket alle Gott, BWV 386, chor032, with three stanzas in Martin Rinckart's German (1636) and in Catherine Winkworth's English, "Now thank we all our God" (1858).

Other well-known tunes in the set include Ein feste Burg (chor020), Jesu, meine Freude (chor096) and Wachet auf (chor179).
