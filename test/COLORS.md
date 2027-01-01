# Colors and screenshots

The colors file *lee.vim* is a Black background theme. The screenshots below
come from the sample inputs in this *test* folder (`plsql.pls`,
`select_fold.sql`, and the other `*.sql` files used for highlighting checks).
Image files stay in the repository `images/` directory.

*plsql.vim* works just fine with *elflord* and other color schemes that ship
with vim. *lee.vim* uses some highlight groups the common color files do not
while folding together some that the common color groups separate.

## lee.vim color file

*lee.vim* provides separate colors for *Numbers* and *Boolean*, *Constant* (strings) and *Character* (double quoted identifiers) while the common color files combine them. 

> The rationale for separating *Character* to a different color is that double quoted literal strings are mapped to *Character*.
> Double Quoted literals in SQL are identifiers (object names) that are case sensitive and may contain spaces. Since they are really
> table and column names, or column aliases, in your program rather than string literal data, they deserve a color
> closer to what you use for *Normal*. *lee.vim* makes them Cyan which is close to the Electric Blue of *Normal*.

*lee.vim* folds *Repeat* and *Conditional* groups into *Statement* while the common color files show them in a different color.

I use the same color scheme via a [ruby-rouge plsql lexer](https://lee-lindley.github.io/plsql/sql/2022/03/20/Ruby-Rouge-Lexer-PLSQL.html) in [my blog](https://lee-lindley.github.io/).

If you want the colors file demonstrated here, install *colors/lee.vim* from the repository into *~/.vim/colors* (or *%USERPROFILE%/vimfiles/colors* on Windows). See [Installation](../README.md#installation) in the main README.

## Screenshots

### New PL/SQL syntax file with *lee.vim* color file

SQL and PL/SQL keywords are the same color. You can choose separate colors for Oracle Reserved keywords from Oracle non-Reserved keywords if desired (Statement, Keyword), but we do not try to separate SQL and PL/SQL keywords. The original implementation did so without considering context (which would greatly complicate the lexer), and the result seems more distracting than useful.  You can get it back with the *legacy* setting discussed in the main README if you prefer it.

| Screenshots 2 |
|:--:|
| ![screenshot1_new_lee.gif](../images/screenshot1_new_lee.gif) |
| ![screenshot2_new_lee.gif](../images/screenshot2_new_lee.gif) |

### Original PL/SQL syntax file with *lee.vim* color file

Notice the distinction between some SQL keywords and others. Also note some parsing is broken, in particular the Q-quote operator (q'!text!').

| Screenshots 3 |
|:--:|
| ![screenshot1_original_lee.gif](../images/screenshot1_original_lee.gif) |
| ![screenshot2_original_lee.gif](../images/screenshot2_original_lee.gif) |

### New PL/SQL syntax file using legacy setting with *lee.vim* color file

Much of it matches up with the original with better parsing of literals and support for more Oracle syntax and keywords.

| Screenshots 4 |
|:--:|
| ![screenshot1_new_legacy_lee.gif](../images/screenshot1_new_legacy_lee.gif) |
| ![screenshot2_new_legacy_lee.gif](../images/screenshot2_new_legacy_lee.gif) |

### New PL/SQL syntax file with *elflord.vim* color file

| Screenshots 5 |
|:--:|
| ![screenshot1_new_elflord.gif](../images/screenshot1_new_elflord.gif) |
| ![screenshot2_new_elflord.gif](../images/screenshot2_new_elflord.gif) |

### Original PL/SQL syntax file with *elflord.vim* color file

| Screenshots 6 |
|:--:|
| ![screenshot1_original_elflord.gif](../images/screenshot1_original_elflord.gif) |
| ![screenshot2_original_elflord.gif](../images/screenshot2_original_elflord.gif) |

### New PL/SQL syntax file using legacy setting with *elflord.vim* color file

| Screenshots 7 |
|:--:|
| ![screenshot1_new_legacy_elflord.gif](../images/screenshot1_new_legacy_elflord.gif) |
| ![screenshot2_new_legacy_elflord.gif](../images/screenshot2_new_legacy_elflord.gif) |

### New PL/SQL syntax file with *ron.vim* color file

| Screenshots 8 |
|:--:|
| ![screenshot1_new_ron.gif](../images/screenshot1_new_ron.gif) |
| ![screenshot2_new_ron.gif](../images/screenshot2_new_ron.gif) |

### Original PL/SQL syntax file with *ron.vim* color file

| Screenshots 9 |
|:--:|
| ![screenshot1_original_ron.gif](../images/screenshot1_original_ron.gif) |
| ![screenshot2_original_ron.gif](../images/screenshot2_original_ron.gif) |

### New PL/SQL syntax file using legacy setting with *ron.vim* color file

| Screenshots 10 |
|:--:|
| ![screenshot1_new_legacy_ron.gif](../images/screenshot1_new_legacy_ron.gif) |
| ![screenshot2_new_legacy_ron.gif](../images/screenshot2_new_legacy_ron.gif) |

### Screenshot Demonstrating Fold Column

The file used to produce this screenshot is *select_fold.sql* in the *test* folder.

| Screenshot 11 - Fold Demonstration |
|:--:|
| ![screenshot_select_fold.gif](../images/screenshot_select_fold.gif) |

### vimdiff with *torte*

I do not like syntax colors getting in my way when looking at a diff. I also prefer all the text that is the same to fade into the background a bit.  For that purpose the *torte* colorscheme serves well. The *.vimrc* fragment that selects *torte* for diffs is in the main README [Installation](../README.md#installation) section.

| Screenshot 12 - vimdiff with *torte* colorscheme and no syntax highlighting |
|:--:|
| ![screenshot_diff.gif](../images/screenshot_diff.gif) |
