<img src="https://dwiddows.github.io/rendernote/images/rendernote_logo.svg" alt="RenderNote" width="200">

RenderNote takes a music score and prepares each part for playing along live, with the audio of the whole piece to follow.
A LilyPond score goes in, and one HTML file comes out that opens in any browser.

[![Silent Night in Ribbons: each voice a coloured ribbon of its pitches, above the same notes in the score](https://dwiddows.github.io/rendernote/images/ribbons-silent-night.jpg)](https://dwiddows.github.io/rendernote/examples/silent-night/Silent-Night.html)

In Ribbons, each part is a coloured ribbon of its pitches, sliding along above the same notes in the score, so singers who don't read music can follow their line by eye.
Try [Silent Night](https://dwiddows.github.io/rendernote/examples/silent-night/Silent-Night.html), or see [all the examples](https://dwiddows.github.io/rendernote/examples/).

You need [LilyPond](https://lilypond.org/download.html) (on a Mac, `brew install lilypond`).
Then:

```
pip install rendernote
rendernote your-score.ly
```

This writes an HTML file named after the score's title, next to the score.
Open it, choose a part, and tap any note to play from there.

To try it on the example score:

```
git clone https://github.com/dwiddows/rendernote
rendernote rendernote/examples/scarborough-fair.ly
```
There's a simple 2-part demo example of [Scarborough Fair](https://dwiddows.github.io/rendernote/examples/Scarborough-Fair.html),
created from this [Scarborough Fair Easy Duet](http://musescore.com/user/6157466/scores/8300549) on MuseScore.

The parts and backing track for [Moon River trombone quartet video](https://youtu.be/I_E8MWM5BTQ) were made using RenderNote.
It should easily scale to many more parts. The parts can be shared and recorded anywhere, and then gathered and mixed later.

[DESIGN.md](https://github.com/dwiddows/rendernote/blob/main/DESIGN.md) describes how it works and how to record with it.
MIT licence.
