# xiimemoir — working notes

`xiimemoir.cls` is a dozenal (base 12) document class built on `memoir`.
This file records where version 0.4 stands so that work can resume from
the repository alone.

## Files

| File | Purpose |
|---|---|
| `xiimemoir/xiimemoir.cls` | the class, version 0.4 (preliminary) |
| `xiimemoir/xiimemoir-test.tex` | test document exercising every feature |
| `preamble/dozenal-preamble.tex` | the same counter engine as a standalone preamble, for documents that cannot use the class (for example journal submissions) |
| `preamble/dozenal-test.tex` | test document for the preamble (article class) |
| `dozenal/` | unmodified CTAN `dozenal` package v7.2 by Donald P. Goodman (LPPL) |

## Building

    pdflatex xiimemoir-test
    pdflatex xiimemoir-test
    makeindex xiimemoir-test.idx
    pdflatex xiimemoir-test

Version 0.4 compiles with no errors under pdflatex, lualatex and xelatex
on TeX Live 2023. It has not yet been tried on MiKTeX.

## How it works

- `\X` and `\E` are the digits ten and eleven. By default they are a
  rotated 2 and a reflected 3 built from the current font (in math, from
  the math font in the current style, so scripts use the real script
  size). They are `\protected`, so they survive the `.aux` and `.toc`
  files.
- In italic and slanted text both digits lean the same way as the font:
  the reflected 3 is sheared by twice the font's slant, and the rotated
  2 is shifted sideways so that its spacing stays even.
- `\@arabic` is redefined to print in base 12, which converts every
  counter printed with `\arabic`.
- Bibliography: numeric labels and `\cite` numbers print in base 12.
  The `.aux` file still holds decimal values; `\bibcite` is wrapped so
  the conversion happens when a citation is printed. Non-numeric labels
  such as [Knu84] and the contents of entries stay as written. Tested
  with a hand-written `thebibliography` and with BibTeX style `plain`.
- `\dozenal{<integer expression>}` converts a typed number.
- Index: arabic page numbers are written to the `.idx` file in decimal so
  that makeindex can sort them, then converted and hyperlinked when the
  index is typeset. Roman page numbers pass through unchanged.

## Class options

- `dozenalfonts` — take the digits from the `dozenal` package's fonts
  (loaded with `nocounters,typeone`) instead of the rotated and reflected
  glyphs. Tested: compiles cleanly and embeds Type 1 outlines.
- `bare` — skip the standard package set.
- Any other option is passed to `memoir`.

## Standard package set

amsmath, amssymb, xcolor, listings, tcolorbox, hyperref, ntheorem.

Environments: `theorem`, `lemma`, `proposition`, `corollary`,
`definition`, `example`, `remark` (one counter, numbered within
chapters), `proof`, `code` (boxed listing with line numbers), `notebox`.

hyperref is loaded with `hidelinks, bookmarksnumbered, linktoc=all`.
PDF bookmarks and page anchors use plain X and E for the two digits.

## Known gaps

- **cleveref** is not loaded. References to several labels at once, as in
  `\cref{a,b,c}`, fail because cleveref sorts using the printed number.
  Single references work. Needs a patch so cleveref reads counter values.
- **natbib and the cite package** are untested with dozenal citations.
  Sorting or compressing citations ([3-5]) does arithmetic on the
  numbers and will need a patch. **biblatex** is untested as well.
- **Index entries with their own formatting**, such as
  `\index{x|textbf}`, show decimal page numbers.
- **Anything that does arithmetic on `\thepage`** instead of
  `\value{page}` breaks from page ten onwards.
- **House styles** (colours, theorem fonts, box look) are first guesses.
- **Not yet tested with the class:** thmtools, algorithm2e, algorithmicx,
  glossaries, imakeidx, biblatex.

## Licences

The files in `xiimemoir/` and `preamble/` are original work under the
repository's MIT licence. The base-12 conversion uses the same rounding
idea as David Kastrup's `\basexii` in the `dozenal` package, written
independently. `dozenal/` is under the LPPL 1.3 and is unmodified.
