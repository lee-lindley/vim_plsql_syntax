# vim_plsql_syntax

[![syntax-tests](https://github.com/lee-lindley/vim_plsql_syntax/actions/workflows/syntax-tests.yml/badge.svg)](https://github.com/lee-lindley/vim_plsql_syntax/actions/workflows/syntax-tests.yml)

Provides for syntax highlighting of Oracle SQL and PL/SQL files in *vim*, including scripts that mix in SQL\*Plus commands (commmon in deployment code).

Repository includes

    syntax/plsql.vim
    ftplugin/plsql.vim
    doc/plsql.txt
    colors/lee.vim

[Syntax Highlighting for PL/SQL in vim](https://lee-lindley.github.io/oracle/plsql/sql/vim/2022/04/29/vim-plsql-syntax.html) describes how I came to create this repository.

## Features

- Oracle SQL and PL/SQL highlighting through 19c, including Q-quotes
- Optional syntax folding
- Highlighting for a subset of SQL*Plus commands and define variables
- *ftplugin/plsql.vim* for comments and optional folding
- *colors/lee.vim*, a black-background color file
- Vim help in *doc/plsql.txt* (`:help plsql.txt`)

## Content

- [Installation](#installation)
    - [Install Script](#install-script)
    - [Manual Install](#manual-install)
    - [Color Scheme (optional)](#color-scheme-optional)
    - [Suggested vimrc Additions](#suggested-vimrc-additions)
- [Options](#options)
- [plsql.vim syntax file](#plsqlvim-syntax-file)
    - [Folding](#folding)
        - [Procedures and Functions](#procedures-and-functions-folding)
        - [Parentheses Folding](#parentheses-folding)
        - [*SELECT*/*FROM* Folding](#selectfrom-folding)
        - [*UPDATE/MERGE SET* Folding](#updatemerge-set-folding)
    - [SQL*Plus syntax coverage](#sqlplus-syntax-coverage)
- [lee.vim color file](#leevim-color-file)
- [Screenshots](#screenshots)
- [Tests](#tests)
- [Contributing](#contributing)
- [Credits](#credits)
- [License](#license)


## Installation

Vim 9.0 and later already include a version of *syntax/plsql.vim* and *ftplugin/plsql.vim*, so no install is needed to use what ships with Vim. Install from this repository if you have an older Vim, or want changes from this repository before they reach a Vim release.

The files are placed under your home directory. Do not put them in the common location under Program Files (or /usr/local/share unless you know what you are doing) because those can be clobbered by a reinstall or upgrade of vim.

### Install Script

From a clone of this repository, or an unpacked release archive from 
the [Releases page](https://github.com/lee-lindley/vim_plsql_syntax/releases), run

    bash install.sh

That 

- copies `syntax/plsql.vim`, `ftplugin/plsql.vim`, and `doc/plsql.txt` into `~/.vim` on Linux and macOS, or into `~/vimfiles` in Git Bash on Windows.
- It first backs up any existing copies under `~/.vim_plsql_backup/<YYYYMMDD-HHMMSS>/`.
- It then runs `:helptags` on the destination `doc` folder. 
    - Override the destination with a directory argument or `--dest DIR`, 
    - the backup root with `--backup-dir DIR`. 
    - Use `--nvim` for `~/.config/nvim`, 
    - and `--no-doc` to skip the help file. 
- `bash install.sh --help` lists the options, including `--dry-run`.
- Putting this repository on Vim's `'runtimepath'` with a plugin manager still works. After a plugin-manager install, run `:helptags` on that copy's `doc` directory.

### Manual Install

If you are on Unix, create directories *~/.vim/ftplugin*, *~/.vim/syntax* and *~/.vim/doc* if they do not already exist. On windows it is your %USERPROFILE% folder (usually C:\Users\YourLoginName) and below that *vimfiles/ftplugin*, *vimfiles/syntax* and *vimfiles/doc*.

* Install *syntax/plsql.vim* into *~/.vim/syntax* (or *%USERPROFILE%/vimfiles/syntax* on Windows).
* Install *ftplugin/plsql.vim* into *~/.vim/ftplugin* (or *%USERPROFILE%/vimfiles/ftplugin* on Windows).
* Install *doc/plsql.txt* into *~/.vim/doc* (or *%USERPROFILE%/vimfiles/doc* on Windows), 
    * then run `:helptags ~/.vim/doc`.

### Color Scheme (optional)

If you want the color file demonstrated in [test/COLORS.md](test/COLORS.md), create *~/.vim/colors* (or *%USERPROFILE%/vimfiles/colors* on Windows) if needed and install *colors/lee.vim* from the repository into it. The install script does not install it. Then add the command *colorscheme lee.vim* to your .vimrc or \_vimrc file as shown in the next section.

These configuration files can be used independently. *plsql.vim* works just fine with *elflord* and other color schemes that ship with vim. *lee.vim* uses some highlight groups the common color files do not while folding together some that the common color groups separate. This is discussed in [test/COLORS.md](test/COLORS.md).

### Suggested vimrc Additions

You might want to add the following to your *.vimrc* (or *_vimrc* file on windows):

```vim
syntax enable
colorscheme lee
au BufNewFile,BufRead *.sql,*.pls,*.tps,*.tpb,*.pks,*.pkb,*.pkg,*.trg set filetype=plsql
au BufNewFile,BufRead *.sql,*.pls,*.tps,*.tpb,*.pks,*.pkb,*.pkg,*.trg syntax on
```

You could also make the colorscheme switch with an auto command upon syntax file load rather than setting it for all files. If so it would need to be after the line that turns syntax on. For example if you want colorscheme **elflord** for most files, but **lee** for Oracle files, then...

```vim
colorscheme elflord
au BufNewFile,BufRead *.sql,*.pls,*.tps,*.tpb,*.pks,*.pkb,*.pkg,*.trg set filetype=plsql
au BufNewFile,BufRead *.sql,*.pls,*.tps,*.tpb,*.pks,*.pkb,*.pkg,*.trg syntax on
au Syntax plsql colorscheme lee
```

If you want to turn on folding, and optionally open all folds when the file is loaded (default when you turn on folding is to start with all folds closed), add the following to *.vimrc*.  The order matters. *plsql_fold* must be set before loading the syntax file and the auto command to open all folds (zR) must come after the auto commands to load the syntax file.

```vim
let plsql_fold = 1
" let plsql_disable_procedure_fold = 1
au BufNewFile,BufRead *.sql,*.pls,*.tps,*.tpb,*.pks,*.pkb,*.pkg,*.trg set filetype=plsql
au BufNewFile,BufRead *.sql,*.pls,*.tps,*.tpb,*.pks,*.pkb,*.pkg,*.trg syntax on
au Syntax plsql colorscheme lee
au Syntax plsql normal zR
au Syntax plsql set foldcolumn=2 "optional if you want to see choosable folds on the left
```

As noted in the [Folding](#folding) section you may encounter files where vim takes a very long time to parse the syntax of a plsql file. The most likely cause is that the code author does not put procedure names on the closing END statement of the procedure. Although I do so religiously, many people do not. If I'm working on someone else's code I may put a project level *.vimlocal* file in the directory containing this variable setting:

```vim
:let plsql_disable_procedure_fold = 1
```

In my main *.vimrc* or *_vimrc* I have a directive to read any local settings file but not complain if there is not one present. This must come before the autocommands to load the syntax file.

```vim
silent! so .vimlocal
```

I do not like syntax colors getting in my way when looking at a diff. I also prefer all the text that is the same to fade into the background a bit.  For that purpose the *torte* colorscheme serves well. This code from my *.vimrc* selects *torte* and avoids syntax highlighting when we are running a diff, while implementing most of the options discussed above when we are not running a diff.


```vim
" Allow for local set/let of variables
silent! so .vimlocal
if &diff 
    syntax off
    colorscheme torte
else
    colorscheme lee
    syntax enable
    let plsql_fold = 1
    au BufNewFile,BufRead *.sql,*.pls,*.tps,*.tpb,*.pks,*.pkb,*.pkg,*.trg set filetype=plsql
    au BufNewFile,BufRead *.sql,*.pls,*.tps,*.tpb,*.pks,*.pkb,*.pkg,*.trg syntax on
    " au Syntax plsql colorscheme lee
    au Syntax plsql normal zR
    au Syntax plsql set foldcolumn=2 "optional if you want to see choosable folds on the left
endif
```

The vimdiff screenshot with *torte* is in [test/COLORS.md](test/COLORS.md).

## Options

Set these in your *.vimrc* before the syntax file loads. Defaults are 0. See also `:help plsql-options`.

| Option | Default | Effect | Mode notes |
| --- | --- | --- | --- |
| `g:plsql_fold` | 0 | Enables syntax folding. `ftplugin/plsql.vim` sets `foldmethod=syntax`. | Must be set before the syntax file and ftplugin load. |
| `g:plsql_disable_procedure_fold` | 0 | Skips PROCEDURE/FUNCTION folds. | Only used when `g:plsql_fold` is 1. Recommended if END statements omit the procedure name. |
| `g:plsql_legacy_sql_keywords` | 0 | Restores the older SQL keyword split (`plsqlSQLKeyword`) and links `plsqlSymbol` to Normal. | Also keeps the older column-0 SQL*Plus `SET` rule. See [SQL*Plus syntax coverage](#sqlplus-syntax-coverage). |
| `g:plsql_space_errors` | 0 | Highlights trailing whitespace and spaces before a tab. | The two `no_*` options below apply only when this is 1. |
| `g:plsql_no_trail_space_error` | 0 | Skips trailing-whitespace errors. | Only when `g:plsql_space_errors` is 1. |
| `g:plsql_no_tab_space_error` | 0 | Skips space-before-tab errors. | Only when `g:plsql_space_errors` is 1. |
| `g:plsql_highlight_triggers` | 0 | Highlights `INSERTING`, `UPDATING`, and `DELETING` as trigger predicates. | |
| `g:plsql_bracket_error` | 0 | Enables extra parenthesis and bracket error matching. | The syntax file notes this may have been copied from *c.vim*. |

## plsql.vim syntax file

The syntax file from this repository replaces the functionality of the *plsql.vim* file that ships with vim versions 8 and earlier (it was last updated
for Oracle 9). 

> Release v20220821_1.4 (tag r1.4) of this syntax file was submitted to the *vim* maintainers for inclusion in *vim* version 9.

> Release v20220924_1.5 (tag r1.5) of this syntax file was submitted to the *vim* maintainers for inclusion in *vim* version 9.

Relative to the original *plsql.vim*, this update adds keywords and syntax through Oracle version 19c.  It fixes Q-quote operator syntax, exponential notation and assorted oddities, plus adds optional folding.

It does away with trying to separate SQL from PL/SQL keywords unless `g:plsql_legacy_sql_keywords` is set. See [Options](#options).

Behavior was changed for highlight groups *plsqlSymbol* and *plsqlSQLKeyword*. If you want the original behavior, set `g:plsql_legacy_sql_keywords` as described in [Options](#options); however, that legacy mode loses many of the features and bug fixes. It may go away in future.

We also added highlighting for some *SqlPlus* commands and define variables. See [SQL*Plus syntax coverage](#sqlplus-syntax-coverage).

### Folding

To turn on syntax folding, set `g:plsql_fold` as in [Options](#options) and reload the syntax file:

```vim
:let plsql_fold = 1
:set syntax=plsql
```

If you habitually do not put the procedure/function name in the *END* statement of the definition, you might want to disable folding for procedures with `g:plsql_disable_procedure_fold`. See [Options](#options).

```vim
:let plsql_disable_procedure_fold = 1
:set syntax=plsql
```

The reason is that it will search to the end of the file on each procedure/function declaration looking for it.  On a large file without the procedure name in closing END statement searching to the end for each match can be expensive.

In the [Installation](#installation) section there are some suggestions for your *.vimrc* file, including how to turn on folding automatically without having to open all folds every time you open a file.

Folding is defined for

* PROCEDURE/FUNCTION
* multi-line comments
* multi-line string literals including those created with the Q-quote operator
* BEGIN ... END; blocks including those that encompass the body of a procedure if the procedure is not matched
* CASE ... END conditional blocks, both SQL and PL/SQL (END CASE;)
* IF ... END IF; conditional blocks
* LOOP ... END LOOP; repeat blocks
* CURSOR ... ;
* ( ... ) parentheses groups
* *SELECT* ... *FROM* 
* *UPDATE/MERGE SET* assignments

#### Procedures and Functions Folding

Folding for Procedures and Functions is limited. It only works if the *END* statement includes the procedure/function name before the semicolon. Although Oracle makes it optional, we cannot. If you do not have the procedure/function name in the *END* statement, you can still fold the *BEGIN/END* block that comprises the procedure body, but the specification part will not fold.

One tricky thing about folding Procedures and Functions, is that if your cursor is on the top line and on that line there is an opening paren for a multi-line paren group (method parameters), and you do **zc**, the paren group will fold first.  You must move your cursor below the closing paren to fold the Procedure/Function or else use **zC** to fold both.

Independent *BEGIN/END* blocks inside the procedure body cannot fold.  If *plsqlBlock* was contained in *plsqlProcedure*, it would start at the *BEGIN* keyword of the Procedure and consume it along with the *END* keyword. There does not appear to be any way to make them coexist using methods I tried.

Local Procedures and Functions in the specification (between *IS* (or *AS*) and *BEGIN*) can fold if they meet the other criteria (named *END* statement). Unlike the outer Procedure/Function, an unmatched local method cannot fold on the *BEGIN/END* pair.

#### Parentheses Folding

One nice thing about parentheses folding is that it can work on SQL *WITH* clauses

```plsql
WITH a AS (
    SELECT
        x, y, z
    FROM mytable
)
, b AS (
    SELECT
        x, y, z
    FROM mytable
)
SELECT * from a,b
;
```

The line beginning "WITH a AS (" through the line containing ")" will fold. The line containing ",b AS (" through the line containing ")" will fold.

> if you put both the closing paren of the first *WITH* clause (aka Common Table Expression or *CTE*),
> and the opening paren of the next *CTE* on the same line, then it lumps it all into a single fold block. Too bad.

This also works with the old style Oracle inline views with the same caveat about closing and opening parens needing to be on separate lines.

For this screenshot *foldcolumn* is set to 2. You can see on the left where folds can be done and what is included in the fold.

| Screenshot 1 - SQL View folding |
|:--:|
| ![screenshot_with_folding.gif](images/screenshot_with_folding.gif) |

#### *SELECT*/*FROM* Folding

If *FROM* is on a line that starts only with white space, then it will not be included in the fold. If *FROM* is on the same line with something inside the select list, it will be scooped up into the fold (which is probably not what you want).  In the preferred case only the line with *SELECT* and all lines up until the line with *FROM* will fold.  *SELECT*/*FROM* pairs in column list scalar subqueries will be consumed recursively and can fold as well (though it seems unlikely you would want to considering you are returning a single value in the select list).

As with the example in [Parentheses Folding](#parentheses-folding), if the *SELECT* keyword shares a line with a prior foldable end match, such as a closing paren, then it will collapse with it into a single fold. That makes this example ugly:

```plsql
WITH a AS (
    SELECT ...
    FROM abc
    WHERE ...
) SELECT     abc
            ,def
            ,ghi
FROM a;
```
If you fold the Parentheses group starting on any line, it will fold everything up until the bottom *FROM* as it consumes the second logical fold group (SELECT/FROM) along with the Parentheses group.

#### *UPDATE/MERGE SET* Folding

The comma separated list of assignments after the *SET* keyword, whether in an *UPDATE* statement or in the *WHEN NOT MATCHED THEN UPDATE* section of a *MERGE*, can be a long list. We can
fold the assignments.

Other components of a *MERGE* are inside parentheses which can be folded.

If the term that ends the *SET* assignments is on a separate line, then it is not included in the fold.  This is similar to the discussion about *FROM* in [*SELECT*/*FROM* Folding](#selectfrom-folding).

### SQL*Plus syntax coverage

The syntax file highlights a subset of SQL*Plus. Matching is case insensitive. Commands below are the `plsqlSqlPlus*` rules in `syntax/plsql.vim`. A trailing backslash continues the command or `REM` comment onto the next line.

| Construct | What is highlighted | Notes |
| --- | --- | --- |
| `SET` *documented system variable* | whole line as `plsqlSqlPlusCommand` | Regular mode only. Leading whitespace is allowed. Abbreviations follow Oracle's SQL*Plus *SET System Variable Summary* (for example `SET pages 0`, `SET serverout on`). A column named like a setting stays SQL when it is assigned a value, including `SET time = SYSDATE` and `SET time` with `=` on the next line. `SET` itself is not abbreviated. |
| `PROMPT`, `DEFINE`, `ACCEPT`, `EXEC`, `HOST`, `SHOW`, `VAR`, `VARIABLE`, `COL`, `WHENEVER`, `TIMING` | whole line as `plsqlSqlPlusCommand` | Must start at column 0. After the command name the next character must be a literal space, or the command may stand alone at end of line. |
| `REM` | whole line as `plsqlSqlPlusCommentL` | Same column-0 and space-or-end-of-line rule. Todo words inside the comment are still highlighted. |
| `@` *file*, `@@` *file* | whole line as `plsqlSqlPlusRunFile` | Must start at column 0. No space is required after `@` or `@@`. |
| `&`*name*, `&&`*name* | `plsqlSqlPlusDefine` | Optional trailing `.`. Also highlighted inside string literals and comments. |
| `/` on its own line | `plsqlOperator` | The SQL*Plus statement terminator is not a `plsqlSqlPlus*` group. |

`SET` in regular mode matches only when the next word is one of these documented settings, or a documented abbreviation of one: APPINFO, ARRAYSIZE, AUTOCOMMIT, AUTOPRINT, AUTORECOVERY, AUTOTRACE, BLOCKTERMINATOR, CMDSEP, COLINVISIBLE, COLSEP, CONCAT, COPYCOMMIT, COPYTYPECHECK, DEFINE, DESCRIBE, ECHO, EDITFILE, EMBEDDED, ERRORDETAILS, ERRORLOGGING, ESCAPE, ESCCHAR, EXITCOMMIT, FEEDBACK, FLAGGER, FLUSH, HEADING, HEADSEP, HISTORY, INSTANCE, JSONPRINT, LINESIZE, LOBOFFSET, LOBPREFETCH, LOGSOURCE, LONG, LONGCHUNKSIZE, MARKUP, NEWPAGE, NULL, NUMFORMAT, NUMWIDTH, PAGESIZE, PAUSE, RECSEP, RECSEPCHAR, ROWLIMIT, ROWPREFETCH, SECUREDCOL, SERVEROUTPUT, SHIFTINOUT, SHOWMODE, SQLBLANKLINES, SQLCASE, SQLCONTINUE, SQLNUMBER, SQLPLUSCOMPATIBILITY, SQLPREFIX, SQLPROMPT, SQLTERMINATOR, STATEMENTCACHE, SUFFIX, TAB, TERMOUT, TIME, TIMING, TRIMOUT, TRIMSPOOL, UNDERLINE, VERIFY, WRAP, XMLOPTIMIZATIONCHECK, XQUERY.

SQL `SET` stays SQL: `SET TRANSACTION`, `SET CONSTRAINTS`, `SET ROLE`, `UPDATE ... SET`, and a bare `SET` at the start of an assignment list.

Known limits:

- SQL*Plus commands other than `SET` must start at column 0. Indented `PROMPT`, `DEFINE`, `REM`, `@file`, and similar lines are ordinary SQL/PL/SQL tokens.
- The `REM` and named-command rules need a literal space after the command, or end of line. A tab after `PROMPT` or `REM` does not match. `SET` accepts any whitespace after `SET`.
- Longer SQL*Plus spellings are not recognized: `REMARK`, `EXECUTE`, `COLUMN`. Other common commands such as `START`, `SPOOL`, `CONNECT`, and `!` host commands are not `plsqlSqlPlus*` groups.
- `SET NULL =`, `SET COLSEP =`, and `SET &var ON` are misclassified. `NULL` and `COLSEP` look like assigned columns, and `&var` is not a documented setting name. Unknown settings such as `SET NOTASETTING ON` also stay SQL. New Oracle settings need adding to the list in `syntax/plsql.vim`.
- If `g:plsql_legacy_sql_keywords` is set, `SET` uses the older column-0 exclusion rule from before the variable list (no leading whitespace). In that mode the `plsqlSQLKeyword` definitions override the SQL*Plus `SET` region, so `SET SERVEROUTPUT ON` highlights as ordinary SQL tokens. `WHENEVER` is also a legacy SQL keyword, so `WHENEVER SQLERROR EXIT` is not `plsqlSqlPlusCommand` in legacy mode. Other SQL*Plus commands, `@`/`@@`, `REM`, and substitution variables still highlight as above. See [Options](#options).

## lee.vim color file

The colors file *lee.vim* is a Black background theme. It separates *Numbers* and *Boolean*, *Constant* (strings) and *Character* (double quoted identifiers), and folds *Repeat* and *Conditional* into *Statement*.

The rationale for those choices, and screenshots with *lee.vim*, *elflord.vim*, and *ron.vim*, including the original syntax file and the legacy setting, are in [test/COLORS.md](test/COLORS.md).

| New PL/SQL syntax file with *lee.vim* |
|:--:|
| ![screenshot1_new_lee.gif](images/screenshot1_new_lee.gif) |

## Screenshots

Comparison screenshots of the new syntax file, the original *plsql.vim*, and the legacy setting, plus fold-column and vimdiff examples, live in [test/COLORS.md](test/COLORS.md). Those images are taken from the sample inputs in the *test* folder.

## Tests

Regression tests for the syntax and ftplugin files live in the *test* folder.
See [test/README.md](test/README.md) for how to run them, how to update the
golden dumps, and how CI uses the `syntax-tests` check.

```bash
bash test/run_tests.sh
```

## Contributing

To report a bug, open an issue with a small SQL or PL/SQL sample that shows the highlighting or folding problem.

To send a fix, run `bash test/run_tests.sh`, add a test case for the bug, run `bash test/run_tests.sh --update`, and review the snapshot diff. Then open a pull request. The `syntax-tests` check must pass.

Please do not change legacy-mode behavior (`g:plsql_legacy_sql_keywords`) unless that is the bug you are fixing. These files are also submitted to Vim upstream.

See [test/README.md](test/README.md) for the suite layout, dump updates, and how to add a test case.

## Credits

Maintainer: Lee Lindley.

Previous maintainers of the syntax and ftplugin files: Jeff Lanzarotta, and before him C. Laurence Gonsalves.

From the `syntax/plsql.vim` header:

- Timon Crouzen (TimonC) reported `plsqlUpdate` swallowing highlighting after `UPDATE` used outside `UPDATE ... SET`, contributed `test/update_non_dml.sql` (PR #6), fixed SQL*Plus `SET` with leading whitespace, and contributed `test/set.sql` whitespace and SQL `SET` cases (PR #9).
- Lee Lindley used `get()` with default 0 instead of `exists()`, made procedure folding optional, updated keywords to 19c, refined quoting, separated reserved and non-reserved keywords and functions, revised folding, and distinguished SQL*Plus `SET` from SQL `SET` so UPDATE highlighting is not swallowed by a `plsqlUpdate` region.
- Carsten Czarski added handling for typical SQL*Plus commands (`REM`, `START`, `HOST`, `SET`, and others) and error highlighting for non-breaking space.
- Eugene Lysyonok added folding.
- Geoff Evans and Bill Pribyl added 9i keywords.
- Austin Ziegler added 8i+ features.

From the `ftplugin/plsql.vim` header:

- Enno Konfekt moved handling of optional syntax folding from the syntax file to the ftplugin.

## License

These files are distributed under the same terms as Vim itself (the Vim License; see `:help license`). The license text is in [LICENSE](LICENSE).
