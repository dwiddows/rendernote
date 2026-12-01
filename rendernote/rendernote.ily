%% What Rendernote adds to every score it engraves.
%%
%% Set before this file is included (build.py writes a small wrapper):
%%   rendernote-focus  the part a view is for, or #f for the full score
%%   rendernote-narrow #t for the phone-width engraving of a view
%%   rendernote-line   #t for the whole piece on one line, for Ribbons
%%   rendernote-drop   the tags of the other languages, whose words are left out
%%   rendernote-mode   'shrink  other parts drawn smaller (the page)
%%                     'remove  other parts left out (a part's PDF)
%%                     'midi    no engraving; MIDI with repeats played out

#(define (rn-part-name context)
   "The instrumentName of this staff, or of the group it belongs to."
   (let loop ((ctx context))
     (if (not ctx)
         ""
         (let ((name (ly:context-property ctx 'instrumentName #f)))
           (if (and name (not (equal? name "")))
               (if (string? name) name (markup->string name))
               (loop (ly:context-parent ctx)))))))

%% The parts in score order (the order their staves are created), so the page
%% can list the parts, and name the MIDI tracks, in the same order as the score.
#(define rn-parts '())
#(define (rn-part-order name)
   (or (list-index (lambda (n) (equal? n name)) rn-parts)
       (begin (set! rn-parts (append rn-parts (list name))) (1- (length rn-parts)))))

%% Every note head in the SVG carries its part, when it starts and ends (in
%% quarter notes from the start of the piece), and its pitch, so the page can
%% play from any note and light up the notes that are sounding.
%% Tab numbers carry their timing, pitch and string but no part: a tab staff shows the
%% notes of the staff beside it, so it isn't a part of its own.
#(define (rn-tab? context) (eq? (ly:context-name context) 'TabStaff))
rnNoteTiming =
#(lambda (context)
   (make-engraver
    ((initialize engraver) (if (not (rn-tab? context)) (rn-part-order (rn-part-name context))))
    (acknowledgers
     ((note-head-interface engraver grob source-engraver)
      (let* ((event (ly:grob-property grob 'cause))
             (start (ly:moment-main (ly:context-current-moment context)))
             (len (ly:moment-main (ly:duration-length (ly:event-property event 'duration))))
             (pitch (ly:event-property event 'pitch)))
        (ly:grob-set-property! grob 'output-attributes
          (append
           (list (cons 'class "rn-note"))
           (if (rn-tab? context)
               ;; the string it's played on, 1 the highest, counting down the tab's lines
               (let ((strings (length (ly:context-property context 'stringTunings '())))
                     (pos (ly:grob-property grob 'staff-position 0)))
                 (list (cons 'data-string (number->string (inexact->exact (+ 1 (/ (- strings 1 pos) 2)))))
                       (cons 'data-strings (number->string strings))))
               (list (cons 'data-part (rn-part-name context))
                     (cons 'data-order (number->string (rn-part-order (rn-part-name context))))))
           (list (cons 'data-start (number->string (exact->inexact (* 4 start))))
                 (cons 'data-end (number->string (exact->inexact (* 4 (+ start len)))))
                 (cons 'data-pitch (number->string (+ 60 (ly:pitch-semitones pitch))))))))))))

%% In a part's view, every other staff is drawn at 3/5 size (or left out).
rnFocus =
#(lambda (context)
   (make-engraver
    ((initialize engraver)
     (if (and rendernote-focus
              (not (equal? (rn-part-name context) rendernote-focus)))
         (if (eq? rendernote-mode 'remove)
             (begin
               (ly:context-set-property! context 'keepAliveInterfaces '())
               (ly:context-pushpop-property context 'VerticalAxisGroup 'remove-empty #t)
               (ly:context-pushpop-property context 'VerticalAxisGroup 'remove-first #t))
             (begin
               (ly:context-set-property! context 'fontSize (magnification->font-size 3/5))
               (ly:context-pushpop-property context 'StaffSymbol 'staff-space 3/5)
               (ly:context-pushpop-property context 'StaffSymbol 'thickness 3/5)))))))

\layout {
  \context {
    \Staff
    \consists \rnNoteTiming
    \consists \rnFocus
  }
  \context {
    \TabStaff
    \consists \rnNoteTiming
  }
}

#(if (memq rendernote-mode '(shrink none))
     (ly:parser-include-string
      "\\paper { page-breaking = #ly:one-page-breaking  ragged-bottom = ##t }"))

%% Phones get their own engraving: a page 100 mm wide, so a line holds a few
%% bars at a readable size instead of a whole A4 line shrunk to fit.
#(if rendernote-narrow
     (ly:parser-include-string
      "\\paper { paper-width = 100\\mm  left-margin = 3\\mm  right-margin = 3\\mm  indent = 0  short-indent = 0 }
       \\layout { \\context { \\Staff \\remove Instrument_name_engraver } }"))

%% MIDI: every score gets a \midi output, with its repeats played out, and
%% nothing engraved.
#(if (eq? rendernote-mode 'midi)
     (set! toplevel-score-handler
       (lambda (score)
         (let ((s (ly:make-score
                   (unfold-repeats-fully (ly:music-deep-copy (ly:score-music score))))))
           (ly:score-add-output-def! s (ly:output-def-clone $defaultmidi))
           (collect-scores-for-book s)))))

%% Ribbons: the whole piece on one line, with no titles or footers,
%% so the page can slide it along under the pitch lines. Notes and rests take
%% room in proportion to their length, so the line moves at a steady speed and
%% a rest is as long on the page as it is in time. (Spacing isn't strict, so
%% syllables on quick notes still push the notes apart rather than collide.)
#(if rendernote-line
     (ly:parser-include-string
      "\\paper { page-breaking = #ly:one-line-breaking
                  bookTitleMarkup = \\markup \\null  scoreTitleMarkup = \\markup \\null
                  oddHeaderMarkup = \\markup \\null  evenHeaderMarkup = \\markup \\null
                  oddFooterMarkup = \\markup \\null  evenFooterMarkup = \\markup \\null
                  top-margin = 2\\mm  bottom-margin = 2\\mm }
       \\layout { \\context { \\Score
                    proportionalNotationDuration = #(ly:make-moment 1/16)
                    \\override SpacingSpanner.uniform-stretching = ##t } }"))

%% Words in several languages: leave out the music tagged with the other
%% languages, so this engraving has one language's words.
#(define (rn-tagged-with-any? m tags)
   (any (lambda (t) (memq t (ly:music-property m 'tags))) tags))
#(if (and (pair? rendernote-drop) (not (eq? rendernote-mode 'midi)))
     (let ((handler toplevel-score-handler))
       (set! toplevel-score-handler
         (lambda (score)
           (let ((s (ly:make-score
                     (music-filter (lambda (m) (not (rn-tagged-with-any? m rendernote-drop)))
                                   (ly:score-music score))))
                 (header (ly:score-header score)))
             (for-each (lambda (def) (ly:score-add-output-def! s def)) (ly:score-output-defs score))
             (if (module? header) (ly:score-set-header! s header))
             (handler s))))))
