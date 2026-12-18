%% xiimemoir.cls -- a dozenal (base 12) document class built on memoir
%%
%% PRELIMINARY VERSION 0.7
%%
%% Every arabic-numbered counter prints in base 12: pages, chapters,
%% sections, equations, figures, tables, theorems, footnotes, enumerate
%% items, listing line numbers, the index, and all cross-references.
%% Bibliography labels and \cite numbers are in base 12 as well.  Dates,
%% the contents of bibliography entries, and numbers typed by hand stay
%% decimal.
%%
%% Class options (anything else is passed on to memoir):
%%   dozenalfonts   take the digits ten and eleven from Donald P. Goodman's
%%                  `dozenal' package (designed glyphs in roman, bold and
%%                  italic) instead of a rotated 2 and a reflected 3
%%   unicodedigits  XeLaTeX and LuaLaTeX only: use the font's own turned
%%                  digits (U+218A, U+218B) wherever the current font has
%%                  them, and the drawn digits wherever it does not
%%   bare           do not load the standard package set
%%
%% Standard package set (unless `bare'):
%%   amsmath, ntheorem, listings, tcolorbox, hyperref
%% with theorem, lemma, proposition, corollary, definition, example,
%% remark and proof environments, a `code' environment, and house styles.
%%
%% User commands:
%%   \X  \E              the digits ten and eleven, in text or math
%%   \dozenal{<int>}     a decimal integer expression printed in base 12
%%   \dozenalpage{<p>}   the same, but leaves roman page numbers alone
%%   \decimalcounter{<c>} keep counter <c> in base 10 when printed with \arabic
%%
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{xiimemoir}[2026/12/18 v0.8 dozenal class based on memoir (preliminary)]

\newif\ifxii@goodman
\newif\ifxii@bare
\newif\ifxii@unicode
\DeclareOption{dozenalfonts}{\xii@goodmantrue}
\DeclareOption{bare}{\xii@baretrue}
\DeclareOption{unicodedigits}{\xii@unicodetrue}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{memoir}}
\ProcessOptions\relax
\LoadClass{memoir}
\RequirePackage{etoolbox}

%% ====================================================================
%% 1. The digits
%% ====================================================================
\ifxii@goodman
  % Goodman's fonts.  `nocounters' because this class does the counters.
  \RequirePackage[nocounters,typeone]{dozenal}
  \protected\def\X{\x}
  \protected\def\E{\e}
\else
  \RequirePackage{graphicx}
  \RequirePackage{accsupp}
  % In math the digits are built from the math font's own 2 and 3 in the
  % current style, so scripts get the real script-size font.  In text they
  % follow the surrounding font.  ActualText makes copy-and-paste give
  % U+218A / U+218B instead of "2" / "3".
  \newcommand*\xii@acc[2]{%
    \BeginAccSupp{method=hex,unicode,ActualText=#1}#2\EndAccSupp{}}
  \newcommand*\xii@turn[1]{\rotatebox[origin=c]{180}{#1}}
  % Vertical placement of the turned 2.  Turning a box about its centre
  % uses the box height from the font metrics, which is not the height of
  % the ink (in T1 Latin Modern the metric is about 0.4pt short), so the
  % turned digit would dip below the baseline.  The ink of a lining 2 runs
  % from the baseline to a top that overshoots like a round letter.  Turned
  % correctly, the round end should overshoot the baseline by the same
  % amount as the bottom of a 0.  Measured on Latin Modern, that puts the
  % top of the turned digit at a fixed multiple of the x-height:
  % 1.498 (medium roman, italic, small caps, all sizes), 1.45 (bold),
  % 1.48 (sans serif), 1.42 (typewriter).  The box depth enters because
  % XeTeX reports the true depth of a glyph with a round base, and the
  % rotation is about the centre of height plus depth.
  % \xii@raised{<dimen>}{<box>} raises without changing the line's depth.
  \newcommand*\xii@raised[2]{%
    \setbox\tw@\hbox{\raise#1\hbox{#2}}\dp\tw@\z@\box\tw@}
  \newcommand*\xii@setfac{%
    \edef\reserved@a{\ttdefault}\edef\reserved@b{\sfdefault}%
    \def\xii@fac{1.498}%
    \ifx\f@family\reserved@b\def\xii@fac{1.48}\fi
    \if b\expandafter\@car\f@series\@nil\def\xii@fac{1.45}\fi
    \ifx\f@family\reserved@a\def\xii@fac{1.42}\fi}
  \def\xii@boldname{bold}
  % A reflected italic 3 leans the wrong way.  Shearing it by twice the
  % font's slant restores the lean while keeping the italic design.
  \newcommand*\xii@shear[2]{%
    \setbox\z@\hbox{#2}%
    \hbox to\wd\z@{%
      \ifdefined\pdfsetmatrix
        \pdfsave\pdfsetmatrix{1 0 #1 1}\rlap{\box\z@}\pdfrestore
      \else\ifdefined\pdfextension
        \pdfextension save\relax\pdfextension setmatrix{1 0 #1 1}%
        \rlap{\box\z@}\pdfextension restore\relax
      \else\ifdefined\XeTeXversion
        \special{x:gsave}\special{pdf:btrans matrix 1 0 #1 1 0 0}%
        \rlap{\box\z@}\special{pdf:etrans}\special{x:grestore}%
      \else
        \rlap{\box\z@}%
      \fi\fi\fi
      \hss}}
  \newcommand*\xii@flip[1]{%
    \ifdim\fontdimen\@ne\font=\z@
      \reflectbox{#1}%
    \else
      \xii@shear{\strip@pt\dimexpr2\fontdimen\@ne\font\relax}{\reflectbox{#1}}%
    \fi}
  \newcommand*\xii@mX[2]{\xii@acc{218A}{%
    \setbox\z@\hbox{$\m@th#1 2$}%
    \let\xii@mf\textfont
    \ifx#1\scriptstyle\let\xii@mf\scriptfont\fi
    \ifx#1\scriptscriptstyle\let\xii@mf\scriptscriptfont\fi
    \def\xii@fac{1.498}%
    \ifx\math@version\xii@boldname\def\xii@fac{1.45}\fi
    \dimen@ii=\dimexpr\xii@fac\fontdimen5\xii@mf\z@-\ht\z@+\dp\z@\relax
    \xii@raised{\dimen@ii}{\xii@turn{\box\z@}}}}
  \newcommand*\xii@mE[2]{\xii@acc{218B}{\reflectbox{$\m@th#1 3$}}}
  \newcommand*\xii@mathX{{\mathpalette\xii@mX\relax}}
  \newcommand*\xii@mathE{{\mathpalette\xii@mE\relax}}
  % A rotated italic 2 keeps its lean but lands too far left by
  % (slant x height); shift it back without changing its width.
  \newcommand*\xii@textX{\leavevmode\xii@acc{218A}{%
    \setbox\z@\hbox{2}%
    \dimen@=\strip@pt\fontdimen\@ne\font\ht\z@
    \xii@setfac
    \dimen@ii=\dimexpr\xii@fac\fontdimen5\font-\ht\z@+\dp\z@\relax
    \kern\dimen@\xii@raised{\dimen@ii}{\xii@turn{\box\z@}}\kern-\dimen@}}
  \newcommand*\xii@textE{\leavevmode\xii@acc{218B}{\xii@flip{3}}}
  \protected\def\X{\ifmmode\expandafter\xii@mathX\else\expandafter\xii@textX\fi}
  \protected\def\E{\ifmmode\expandafter\xii@mathE\else\expandafter\xii@textE\fi}
  \ifxii@unicode
    \ifnum0\ifdefined\XeTeXversion 1\fi\ifdefined\directlua 1\fi>\z@
      % Use the real characters where the current font has them.  They
      % copy and search correctly and need no rotation.  In math the
      % upright text font is used at the size of the current math style.
      \RequirePackage{amstext}
      \let\xii@drawntextX\xii@textX
      \let\xii@drawntextE\xii@textE
      \renewcommand*\xii@textX{\leavevmode
        \iffontchar\font"218A \char"218A \else\xii@drawntextX\fi}
      \renewcommand*\xii@textE{\leavevmode
        \iffontchar\font"218B \char"218B \else\xii@drawntextE\fi}
      \renewcommand*\xii@mathX{{\text{\normalfont\xii@textX}}}
      \renewcommand*\xii@mathE{{\text{\normalfont\xii@textE}}}
    \else
      \ClassWarningNoLine{xiimemoir}{Option `unicodedigits' needs XeLaTeX
        or LuaLaTeX;\MessageBreak using the drawn digits instead}
    \fi
  \fi
\fi
\protected\def\xii@minus{\ifmmode -\else \textminus\fi}

%% ====================================================================
%% 2. Expandable conversion to base 12
%% ====================================================================
\newcommand*\dozenal[1]{%
  \expandafter\xii@start\expandafter{\the\numexpr#1\relax}}
\def\xii@start#1{%
  \ifnum#1<\z@
    \xii@minus\expandafter\xii@conv\expandafter{\the\numexpr-#1\relax}%
  \else
    \xii@conv{#1}%
  \fi}
\def\xii@conv#1{%
  \ifnum#1<12
    \xii@digit{#1}%
  \else
    % (#1-6)/12 is floor(#1/12), because \numexpr division rounds
    \expandafter\xii@conv\expandafter{\the\numexpr(#1-6)/12\relax}%
    \expandafter\xii@digit\expandafter{\the\numexpr#1-12*((#1-6)/12)\relax}%
  \fi}
\def\xii@digit#1{%
  \ifcase#1 0\or1\or2\or3\or4\or5\or6\or7\or8\or9\or\X\or\E\fi}

%% ====================================================================
%% 3. Counters: every \arabic and \@arabic prints in base 12.
%%
%%    A few packages use \arabic to build internal names or to compare
%%    numbers, which needs plain decimal digits.  \decimalcounter{<name>}
%%    exempts a counter; the internal counters of algorithmicx are
%%    exempted here.  (Its line numbers still print in base 12.)
%% ====================================================================
\def\@arabic#1{%
  \ifcsname xii@dec@\string#1\endcsname\number#1\else\dozenal{#1}\fi}
\newcommand*\decimalcounter[1]{%
  \global\expandafter\let
    \csname xii@dec@\expandafter\string\csname c@#1\endcsname\endcsname\@empty}
\decimalcounter{ALG@Lnr}\decimalcounter{ALG@blocknr}%
\decimalcounter{ALG@tmpcounter}\decimalcounter{ALG@rem}%
\decimalcounter{ALG@nested}\decimalcounter{ALG@storecount}%

%% Bibliography: the numeric labels [1], [2], ... are counters, so they
%% print in base 12 through \@arabic.  The .aux file keeps decimal values
%% and the conversion happens when a citation is printed:
%%   natbib         through \citenumfont (sorting and compressing work)
%%   cite package   by patching its output (sorting and compressing work)
%%   otherwise      by wrapping \bibcite
%% Non-numeric labels such as [Knu84] are left alone, and so is everything
%% inside the entries (years, volumes, pages).
\newcommand*\xii@citelabel[1]{\dozenalpage{#1}}
% The cite package: the stored value is either the number or, with
% hyperref, a link around the number.  Convert the number in both cases.
\def\xii@citeout#1{%
  \expandafter\expandafter\expandafter\xii@co\csname #1\endcsname\@nil}
\def\xii@co#1#2\@nil{%
  \ifx#1\hyper@@link \xii@coh#2\@nil \else \citeform{\dozenalpage{#1#2}}\fi}
\def\xii@coh[#1]#2#3#4\@nil{\hyper@@link[#1]{#2}{#3}{\citeform{\dozenalpage{#4}}}}
\AddToHook{begindocument/before}{%
  \@ifpackageloaded{natbib}%
    {\def\citenumfont#1{\dozenalpage{#1}}}%
    {\@ifpackageloaded{cite}%
      {\def\@cite@out#1{\xii@citeout{#1}}}%
      {\let\xii@bibcite\bibcite
       \def\bibcite#1#2{\xii@bibcite{#1}{\xii@citelabel{#2}}}}}}

%% ====================================================================
%% 4. Index: makeindex cannot parse dozenal page numbers, so arabic pages
%%    go into the .idx file in decimal and are converted when the index
%%    is typeset.  Roman-numbered pages pass through untouched.
%% ====================================================================
\def\xii@arabicpage@a{\csname @arabic\endcsname \c@page}
\def\xii@arabicpage@b{\@arabic\c@page}
\def\xii@idxpage{%
  \ifx\thepage\xii@arabicpage@a \number\c@page
  \else\ifx\thepage\xii@arabicpage@b \number\c@page
  \else \thepage \fi\fi}
% memoir writes "\thepage" for each entry, expanded when the page ships
% out; write "\xii@idxpage" instead, held unexpanded until then.
\pretocmd\@@wrindexhyp{\let\xii@idxpage\relax}{}{\ClassWarning{xiimemoir}{index patch failed}}
\patchcmd\@@wrindexhyp{\thepage}{\xii@idxpage}{}{\ClassWarning{xiimemoir}{index patch failed}}
\patchcmd\@@wrindexhyp{\thepage}{\xii@idxpage}{}{\ClassWarning{xiimemoir}{index patch failed}}
\patchcmd\@@wrindexhyp{\thepage}{\xii@idxpage}{}{\ClassWarning{xiimemoir}{index patch failed}}
\patchcmd\@@wrindexhyp{\thepage}{\xii@idxpage}{}{\ClassWarning{xiimemoir}{index patch failed}}

% \dozenalpage{22} -> 1X ;  \dozenalpage{iv} -> iv
\newcommand*\dozenalpage[1]{%
  \if\relax\detokenize\expandafter{\romannumeral-0#1}\relax
    \dozenal{#1}\else#1\fi}
% memoir tags index pages with \hyperpage; makeindex hands back a single
% page, a list "24, 25", or a range "22--25"
\def\xii@hyperpage#1{%
  \def\xii@sep{}%
  \@for\xii@tmp:=#1\do{%
    \expandafter\xii@zap\expandafter{\xii@tmp}%
    \xii@sep\def\xii@sep{, }%
    \expandafter\xii@hp\xii@tmp--\@nil--\@nil\@@}}
\def\xii@zap#1{\edef\xii@tmp{\zap@space#1 \@empty}}
\def\xii@hp#1--#2--#3\@@{%
  \xii@pagelink{#1}\ifx\@nil#2\else --\xii@pagelink{#2}\fi}
% With hyperref each index page links to its page anchor.  hyperref names
% the anchors with X and E for the digits ten and eleven (page.1X).
\def\xii@pagelink#1{%
  \begingroup\def\X{X}\def\E{E}\xdef\xii@anchor{page.\dozenalpage{#1}}\endgroup
  \hyperlink{\xii@anchor}{\dozenalpage{#1}}}
\AtBeginDocument{\let\hyperpage\xii@hyperpage}

%% ====================================================================
%% 5. Standard package set and house styles
%% ====================================================================
\ifxii@bare\else

\RequirePackage{amsmath}
\RequirePackage{amssymb}
\RequirePackage{xcolor}
\RequirePackage{listings}
\RequirePackage{longtable}
\RequirePackage[most]{tcolorbox}
\RequirePackage[hidelinks,bookmarksnumbered,linktoc=all]{hyperref}
\RequirePackage[amsmath,thmmarks,hyperref]{ntheorem}

\definecolor{xiiink}{HTML}{1F3A5F}
\definecolor{xiipaper}{HTML}{F6F6F3}

% ---- theorems: one counter, numbered within chapters -----------------
\theoremstyle{plain}
\theoremheaderfont{\normalfont\bfseries}
\theorembodyfont{\itshape}
\theoremseparator{.}
\newtheorem{theorem}{Theorem}[chapter]
\newtheorem{lemma}[theorem]{Lemma}
\newtheorem{proposition}[theorem]{Proposition}
\newtheorem{corollary}[theorem]{Corollary}
\theorembodyfont{\normalfont}
\newtheorem{definition}[theorem]{Definition}
\newtheorem{example}[theorem]{Example}
\newtheorem{remark}[theorem]{Remark}
\theoremstyle{nonumberplain}
\theoremheaderfont{\normalfont\itshape}
\theoremsymbol{\ensuremath{\square}}
\newtheorem{proof}{Proof}

% ---- code -------------------------------------------------------------
\lstset{basicstyle=\ttfamily\small, columns=fullflexible, keepspaces=true,
        showstringspaces=false, upquote=true, breaklines=true,
        numberstyle=\footnotesize\color{black!55}, numbersep=8pt}
\tcbset{xiibox/.style={enhanced, colback=xiipaper, colframe=xiiink,
        boxrule=0.5pt, arc=2pt, left=6pt, right=6pt, top=3pt, bottom=3pt,
        fonttitle=\sffamily\small\bfseries}}
% \begin{code}[<listings options>] ... \end{code}: boxed, numbered lines
\newtcblisting{code}[1][]{xiibox, listing only, left=22pt,
        listing options={numbers=left, #1}}
% \begin{notebox}[<title>] ... \end{notebox}
\newtcolorbox{notebox}[1][]{xiibox, title={#1}}

% PDF bookmarks and page labels cannot hold drawn digits: use X and E
\pdfstringdefDisableCommands{\def\X{X}\def\E{E}\def\xii@minus{-}}

\fi
\endinput
