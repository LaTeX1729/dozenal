# xiimemoir — a dozenal document class for LaTeX

`xiimemoir` is a LaTeX document class, built on
[memoir](https://ctan.org/pkg/memoir), that prints every arabic-numbered
counter in base twelve. Pages, chapters, sections, equations, figures,
theorems, footnotes, list items, listing line numbers, citations and the
index all come out in dozenal, and cross-references follow automatically.

The digits ten and eleven are written `\X` and `\E`. By default they are
drawn as a rotated 2 and a reflected 3 (the shapes of the Unicode turned
digits ↊ and ↋).

**Status:** version 0.7, preliminary. It compiles cleanly with pdfLaTeX,
LuaLaTeX and XeLaTeX on TeX Live 2023. On MiKTeX it has been used with
pdfLaTeX to build a book of about a hundred pages (the `duodecimal-book`
repository) without errors; the manual itself and the other two engines
have not yet been tried there.

## Quick start

Put `xiimemoir/xiimemoir.cls` next to your document, then:

```latex
\documentclass[11pt,oneside]{xiimemoir}
\begin{document}
\chapter{First}
Ten is \X, eleven is \E, and a gross is \dozenal{144}.
\end{document}
```

For a document with an index, run `pdflatex` twice, then
`makeindex yourfile.idx`, then `pdflatex` once more.

`xiimemoir/xiimemoir-manual.tex` is the user manual. It shows every
feature as the commands typed followed by what they produce, lists the
packages the class works with, and ends with a chapter on limitations.

## What is in base twelve and what is not

The rule is: anything that has to be in base ten stays in base ten, and
everything else is in base twelve.

| Base twelve | Base ten |
|---|---|
| page, chapter and section numbers | `\today` and other dates |
| equations, figures, tables, theorems | the contents of bibliography entries (years, volumes, pages) |
| footnotes, `enumerate` items, listing line numbers | numbers you type yourself |
| bibliography labels and `\cite` numbers | non-numeric labels such as [Knu84] |
| index page numbers | numbers inside code listings |
| `\ref`, `\pageref`, `\eqref`, the table of contents | |

## Commands

| Command | Result |
|---|---|
| `\X`, `\E` | the digits ten and eleven, in text or math |
| `\dozenal{144}` | a decimal integer expression printed in base twelve |
| `\dozenalpage{22}` | the same, but leaves roman page numbers alone |
| `\decimalcounter{name}` | keep the counter `name` in base ten when printed with `\arabic` |

## Class options

| Option | Effect |
|---|---|
| `dozenalfonts` | take the two digits from Donald P. Goodman's `dozenal` package fonts instead of the rotated 2 and reflected 3 |
| `unicodedigits` | XeLaTeX and LuaLaTeX only: use the font's own turned digits (U+218A, U+218B) wherever the current font has them, and the drawn digits wherever it does not |
| `bare` | do not load the standard package set |
| anything else | passed to `memoir` |

## Standard package set

Unless `bare` is given, the class loads amsmath, amssymb, xcolor,
listings, tcolorbox, hyperref and ntheorem, and defines:

- `theorem`, `lemma`, `proposition`, `corollary`, `definition`,
  `example`, `remark` — one shared counter, numbered within chapters
- `proof`
- `code` — a boxed listing with line numbers
- `notebox` — a titled box in the house style

Contents entries, cross-references, citations and index page numbers are
hyperlinks. Link colours are hidden by default; use `\hypersetup` to show
them.

## Packages

Loaded by the class: memoir, etoolbox, graphicx, accsupp, amsmath,
amssymb, xcolor, listings, tcolorbox, hyperref, ntheorem (and `dozenal`
with the `dozenalfonts` option).

Compiled with the class without errors, with counters in base twelve
where the package prints any:

| Area | Packages |
|---|---|
| Lists and floats | enumitem, caption, subcaption, subfig, float, wrapfig, longtable, booktabs |
| Mathematics | mathtools, bm, physics, cancel, nicematrix, mhchem |
| Tables and layout | array, tabularx, tabularray, multicol, geometry, microtype, babel (English), fontenc T1 with lmodern |
| Graphics | tikz, pgfplots, pdfpages |
| Code and line numbers | fancyvrb, lineno, algorithm2e, algorithm with algpseudocode |
| Citations | natbib (numeric, `sort&compress`, author-year), cite |
| References and notes | varioref, bookmark, footmisc, todonotes, xurl, csquotes, cleveref (single labels only) |
| Theorems | amsthm with thmtools, using the `bare` option |
| Fonts | fontspec with unicode-math under XeLaTeX |

Numbers that are data stay in base ten: siunitx output, pgfplots axis
labels, and the contents of listings.

## Limitations

- **Only counters printed with `\arabic` are converted.** A package that
  prints a number with `\number` or `\the`, or builds its own digits (for
  example siunitx), still prints in base ten. `\alph` and `\roman` are
  unchanged.
- **Arithmetic on printed numbers fails.** Code that calculates with
  `\thepage` or `\thesection` breaks once the value contains a ten or an
  eleven. Use `\value{page}` instead.
- **cleveref is not supported yet.** A reference to several labels at
  once, such as `\cref{a,b,c}`, stops with an error. Single references
  work.
- **biblatex is untested.** natbib and the `cite` package are supported,
  including sorted and compressed citations.
- **Index entries with their own formatting stay decimal.**
  `\index{word|textbf}` prints a base-ten page number. For a single page,
  `\index{word|dozenalpage}` converts it, without a link.
- **Redefined page numbers break the index.** If `\thepage` is given a
  prefix, makeindex rejects the entries.
- **The default digits are constructed, not designed.** They suit a font
  only as well as its 2 and 3 do when turned, and have been looked at in
  Computer Modern only. Copying them out of a PDF depends on the viewer.
  PDF bookmarks show the letters X and E instead.
- **`unicodedigits` has been tried with XeLaTeX only,** using FreeSerif
  and FreeSans. Few fonts contain the two characters.
- **`dozenalfonts` matches Computer Modern only,** in fixed weights and
  sizes; in math its digits are always upright and medium weight.
- **titlesec and fancyhdr should not be loaded,** because memoir replaces
  them.
- **memoir only.** For another class, such as a journal's, use
  `preamble/dozenal-preamble.tex`, which has the same counter conversion
  without the house styles or the index support.
- **imakeidx and glossaries page lists do not work.** Use memoir's own
  index commands.
- **Not yet tried:** biblatex, xindy, minted, and fontspec under
  LuaLaTeX.

## Repository layout

| Path | Contents |
|---|---|
| `xiimemoir/xiimemoir.cls` | the class |
| `xiimemoir/xiimemoir-manual.tex` | the user manual, which is also the test document |
| `xiimemoir/NOTES.md` | working notes: design, status, open items |
| `preamble/` | the counter conversion as a standalone preamble, with its own test |
| `dozenal/` | an unmodified copy of the CTAN `dozenal` package, v7.2 |

## Licence

The files in `xiimemoir/` and `preamble/` are under the MIT licence (see
`LICENSE`). The `dozenal/` folder is Donald P. Goodman's package, under
the LaTeX Project Public License 1.3 (see `dozenal/lppl.txt`); it is
included unmodified and is only needed for the `dozenalfonts` option.
