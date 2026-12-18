# xiimemoir — working notes

`xiimemoir.cls` is a dozenal (base 12) document class built on `memoir`.
This file records where version 0.8 stands so that work can resume from
the repository alone.

## Files

| File | Purpose |
|---|---|
| `xiimemoir/xiimemoir.cls` | the class, version 0.8 (preliminary) |
| `xiimemoir/xiimemoir-manual.tex` | the user manual; also the test document exercising every feature |
| `preamble/dozenal-preamble.tex` | the same counter engine as a standalone preamble, for documents that cannot use the class (for example journal submissions) |
| `preamble/dozenal-test.tex` | test document for the preamble (article class) |
| `dozenal/` | unmodified CTAN `dozenal` package v7.2 by Donald P. Goodman (LPPL) |

## Building

    pdflatex xiimemoir-manual
    pdflatex xiimemoir-manual
    makeindex xiimemoir-manual.idx
    pdflatex xiimemoir-manual

Version 0.8 compiles with no errors under pdflatex, lualatex and xelatex
on TeX Live 2023. On MiKTeX (December 2026) the manual compiles with
pdflatex, and the class built the book in the `duodecimal-book`
repository with pdflatex and makeindex, without errors. lualatex and
xelatex have not yet been tried on MiKTeX.

Version 0.8 differs from 0.7 only in loading longtable. The MiKTeX runs
above were made with 0.7; 0.8 has not yet been tried there.

## How it works

- `\X` and `\E` are the digits ten and eleven. By default they are a
  rotated 2 and a reflected 3 built from the current font (in math, from
  the math font in the current style, so scripts use the real script
  size). They are `\protected`, so they survive the `.aux` and `.toc`
  files.
- In italic and slanted text both digits lean the same way as the font:
  the reflected 3 is sheared by twice the font's slant, and the rotated
  2 is shifted sideways so that its spacing stays even.
- The rotated 2 is also placed vertically (since version 0.7). Rotating
  a box about its centre uses the height in the font metrics, which in
  T1 Latin Modern is about 0.4pt less than the ink, so the digit used to
  dip below the baseline. It is now raised so that its round end
  overshoots the baseline by the same amount as the bottom of a 0. The
  top of the turned digit is set at a multiple of the font's x-height,
  measured on Latin Modern: 1.498 for medium roman, italic and small
  caps at every size, 1.45 for bold, 1.48 for sans serif and 1.42 for
  typewriter. Another typeface may need its own constants; they are in
  `\xii@setfac` and `\xii@mX`.
- `\@arabic` is redefined to print in base 12, which converts every
  counter printed with `\arabic`.
- Bibliography: numeric labels and `\cite` numbers print in base 12.
  The `.aux` file still holds decimal values and the conversion happens
  when a citation is printed: through `\citenumfont` with natbib, by
  patching `\@cite@out` with the cite package (which also handles the
  link hyperref puts around the number), and otherwise by wrapping
  `\bibcite`. Sorting and compressing work with natbib and cite.
- `\decimalcounter{name}` exempts a counter from conversion, for
  packages that use `\arabic` to build internal names or compare
  numbers. The internal counters of algorithmicx are exempted by the
  class.
- `\dozenal{<integer expression>}` converts a typed number.
- Index: arabic page numbers are written to the `.idx` file in decimal so
  that makeindex can sort them, then converted and hyperlinked when the
  index is typeset. Roman page numbers pass through unchanged.

## Class options

- `dozenalfonts` — take the digits from the `dozenal` package's fonts
  (loaded with `nocounters,typeone`) instead of the rotated and reflected
  glyphs. Tested: compiles cleanly and embeds Type 1 outlines.
- `unicodedigits` — under XeLaTeX or LuaLaTeX, use U+218A and U+218B
  from the current font when `\iffontchar` finds them, and the drawn
  digits otherwise; in math the upright text font is used through
  `\text`. Tested with XeLaTeX and FreeSerif/FreeSans. Not tested with
  LuaLaTeX and fontspec, because luaotfload is missing from the test
  environment. Under pdfLaTeX it warns and uses the drawn digits.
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
- **biblatex** is untested (not installed in the test environment).
- **imakeidx and glossaries page lists** write dozenal digits to the
  index file, which makeindex rejects.
- **Index entries with their own formatting**, such as
  `\index{x|textbf}`, show decimal page numbers.
- **Anything that does arithmetic on `\thepage`** instead of
  `\value{page}` breaks from page ten onwards.
- **House styles** (colours, theorem fonts, box look) are first guesses.
- **Not yet tested:** biblatex, xindy, minted, fontspec under LuaLaTeX.

## Package compatibility tests

Version 0.5 was compiled with each of these in a small document, with no
errors and with labels checked in the `.aux` file where the package
prints a counter: enumitem, caption, subcaption, subfig, float, wrapfig,
longtable, booktabs, mathtools, bm, physics, cancel, nicematrix, mhchem,
array, tabularx, tabularray, multicol, geometry, microtype, babel
(English), fontenc T1, lmodern, tikz, pgfplots, pdfpages, siunitx,
fancyvrb, lineno, algorithm2e, algorithm + algpseudocode, natbib
(numbers, sort&compress, author-year), cite (with and without hyperref),
varioref, bookmark, footmisc, todonotes, xurl, csquotes, cleveref
(single label), amsthm + thmtools (with `bare`), fontspec + unicode-math
(XeLaTeX). The manual's Packages chapter lists the same set.

## Licences

The files in `xiimemoir/` and `preamble/` are original work under the
repository's MIT licence. The base-12 conversion uses the same rounding
idea as David Kastrup's `\basexii` in the `dozenal` package, written
independently. `dozenal/` is under the LPPL 1.3 and is unmodified.
