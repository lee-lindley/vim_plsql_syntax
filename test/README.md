# PL/SQL syntax regression tests

This directory holds a headless regression suite for `syntax/plsql.vim` and
`ftplugin/plsql.vim`. It is meant to run locally and as the required GitHub
Actions check `syntax-tests` before merging to `main`.

The suite records **syntax group names**, not colors. It does not load
`colors/lee.vim` or any other colorscheme.

## Purpose

Catch highlighting and folding regressions such as the `plsqlUpdate` bug fixed
in PR #6 and PR #7: a non-DML `UPDATE` (`FOR UPDATE`, `GRANT UPDATE`, trigger
`BEFORE UPDATE`, and similar) could swallow highlighting for the rest of the
file, and a column-0 SQL `SET` clause could be treated as a SQL*Plus command.
`set.sql` also covers SQL*Plus `SET` whitespace, Timon's SQL `SET` cases from
PR #9, and SQL*Plus-looking text inside quoted strings.

Golden dumps catch any change in group names or fold levels. Focused assertions
state the intended behavior of those cases and of the ftplugin options.

## Layout

```
test/
  README.md                 this file
  COLORS.md                 lee.vim notes and README screenshots
  run_tests.sh              runner; exits non-zero on any failure
  common.vim                shared headless setup
  dump_syntax.vim           writes one golden dump per input and mode
  assert_syntax.vim         focused assertions
  plsql.pls                 existing sample inputs; also used for COLORS.md screenshots
  select_fold.sql
  set.sql
  update.sql
  update_non_dml.sql
  with.sql
  dumps/
    default/                expected dumps for the default options
    fold/                   expected dumps with g:plsql_fold = 1
    legacy/                 expected dumps with g:plsql_legacy_sql_keywords = 1
  failed/                   current dumps and diffs after a failure; not committed
```

The existing `*.sql` and `*.pls` inputs stay in `test/` so the screenshots in
[COLORS.md](COLORS.md) remain easy to find. Their contents are not modified by
this suite. Color and screenshot notes that used to live in the root README
are in [COLORS.md](COLORS.md).

## How to run locally

You need Bash, `diff`, and Vim. Git Bash on Windows is supported.

Linux:

```bash
bash test/run_tests.sh
```

Git Bash on Windows, from the repository root:

```bash
bash test/run_tests.sh
```

To pick a specific editor:

```bash
bash test/run_tests.sh --vim /usr/bin/vim
VIM="/c/Program Files/Vim/vim91/vim.exe" bash test/run_tests.sh
```

The runner starts Vim as `vim -N -u NONE -n -es`, puts this repository first on
`'runtimepath'`, opens each input with `filetype=plsql`, and writes dumps that
do not depend on the system copy of `plsql.vim`.

A passing run prints one `OK` line per dump, then the assertion summary, and
exits 0. Any mismatch prints a unified diff and exits non-zero.

## Three modes

Each input is highlighted three times, matching the options documented in the
root `README.md` and in the syntax file header:

| Mode | Setup | What the dump records |
| --- | --- | --- |
| `default` | no extra globals | syntax group of every non-blank token run |
| `fold` | `g:plsql_fold = 1` | the same groups, plus `foldlevel()` on every line |
| `legacy` | `g:plsql_legacy_sql_keywords = 1` | syntax groups with the legacy SQL keyword split |

Fold mode also sources `ftplugin/plsql.vim`, which sets `foldmethod=syntax`.
Recording `foldlevel()` catches a region that never ends and keeps the rest of
the file folded.

Example dump lines:

```
   3| SET{plsqlReserved} abc{plsqlIdentifier} ={plsqlOperator}
   3| fold=1| SET{plsqlReserved} abc{plsqlIdentifier} ={plsqlOperator}
```

Blank source lines are kept so line numbers stay aligned with the input.

## Updating expected files

When a syntax change is intentional:

1. Run `bash test/run_tests.sh --update`.
2. Review `git diff test/dumps`.
3. Confirm every changed group and fold level is intended.
4. Commit the updated dumps together with the syntax or ftplugin change.

Do not commit files from `test/failed/`. After a failing run, that directory
holds the new dumps and the diffs against the committed expected files.

If a dump is missing, the runner tells you to inspect `test/failed/` and then
rerun with `--update`.

## Adding a new test case

1. Prefer adding the construct to an existing input only when that file is not
   also a screenshot source. `update.sql`, `update_non_dml.sql`, `with.sql`,
   `select_fold.sql`, and `plsql.pls` are screenshot inputs; leave their
   contents unchanged unless the screenshot is being updated too.
2. Otherwise add a new file under `test/`, named after the construct, for
   example `test/merge_insert.sql`. Keep the name discoverable.
3. If the new file should be dumped, add its basename to the `INPUTS` list in
   `test/run_tests.sh`.
4. If the case has a specific intent, add assertions to `test/assert_syntax.vim`.
5. Run `bash test/run_tests.sh --update`, review `git diff test/`, and commit
   the new input, dumps, and runner or assertion changes together.

Upstream Vim scans the first 20 lines of a testdir input for
`VIM_TEST_SETUP {ex-command}` comments. This suite does not use that header,
because the three modes are applied by the runner. When preparing files for
Vim, those setup lines can be added there.

## Focused assertions

`assert_syntax.vim` checks intent rather than the whole dump:

- Multi-line SQL `UPDATE ... SET` and `MERGE ... UPDATE SET` lines are not
  `plsqlSqlPlusCommand`.
- In default and fold mode, SQL*Plus commands such as `SET SERVEROUTPUT ON`
  are `plsqlSqlPlusCommand`, including indented and lowercase forms and
  documented abbreviations such as `SET pages 0`.
- Timon's SQL `SET` cases in `set.sql` (`SET TRANSACTION`, `ALTER SESSION SET`,
  `SET order1`, and similar) are not SQL*Plus. Bare `SET` with trailing
  whitespace and a column named like a setting (`SET time = SYSDATE`) are SQL.
- SQL*Plus-looking text inside quoted strings, including multi-line `'...'`
  and `q'[...]'` / `q'{...}'` continuation lines that start with `SET`,
  `PROMPT`, `@file`, `DEFINE`, `REM`, or `WHENEVER`, stays `plsqlStringLiteral`
  and is never `plsqlSqlPlusCommand`, `plsqlSqlPlusRunFile`, or
  `plsqlSqlPlusCommentL`.
- Known remaining misses are listed as expected exceptions, not as intended
  highlighting: `SET NULL =`, `SET COLSEP =`, `SET &var ON`, and unknown
  settings.
- Non-DML `UPDATE` in `GRANT`, `AUDIT`, `FOR UPDATE`, and triggers does not
  swallow the following statement, and `plsqlUpdate` does not appear.
- In fold mode, `GRANT UPDATE` stays at fold level 0, a multi-line
  `UPDATE ... SET` assignment list is folded, and the last line of
  `update_non_dml.sql` returns to fold level 0.
- `ftplugin/plsql.vim` sets `commentstring` to `-- %s`, and `b:undo_ftplugin`
  restores it. With `g:plsql_fold = 1` it also sets `foldmethod=syntax` and
  undo restores that.

Legacy mode currently highlights SQL*Plus `SET` lines as ordinary SQL tokens
because the later `plsqlSQLKeyword` definitions override the SQL*Plus region.
The golden dumps lock that behavior. Default and fold mode still require the
SQL*Plus command group.

## How CI runs

`.github/workflows/syntax-tests.yml` runs on every pull request and on pushes
to `main`. The job name is `syntax-tests`. It uses `ubuntu-latest` and runs
the same `test/run_tests.sh` three times:

1. Ubuntu's packaged Vim from `apt-get install -y vim`
2. Recent stable Vim from `rhysd/action-setup-vim@v1`
3. Recent stable Neovim from the same action

Neovim produced the same dumps as Vim for this suite, so that leg is blocking.
If a future Neovim release diverges, mark only the Neovim step
`continue-on-error: true` and keep the Vim legs required.

## Making `syntax-tests` a required check

After this workflow has run once on a pull request:

1. Open the repository on GitHub.
2. Go to **Settings → Branches**.
3. Add or edit the branch protection rule for `main`.
4. Enable **Require status checks to pass before merging**.
5. Search for `syntax-tests` and select that check.
6. Save the rule.

The check name stays `syntax-tests` because the workflow uses a single job with
that name rather than a matrix of differently named jobs.

## Relation to upstream Vim syntax tests

Vim's own syntax tests live in `runtime/syntax/testdir/` in the `vim/vim`
repository. Their `README.txt` describes the process:

- Put a source file in `input/`, named from the syntax plugin basename, with
  extra cases as `{filetype}_{case}.{ext}`, for example `java_numbers.java`.
- Optional setup goes in the first 20 lines as `VIM_TEST_SETUP {command}`, or
  in `input/setup/{name}.vim`.
- `runtest.vim` opens each input in a terminal Vim, takes screendumps, and
  compares them with `dumps/{name}_00.dump`, `{name}_01.dump`, and so on.
- A failed dump is written to `failed/`. After inspecting it, the new dump is
  moved into `dumps/`.
- `make test` runs the suite. `VIM_SYNTAX_TEST_FILTER` can select a subset.

This repository uses the same ideas that fit a standalone plugin: committed
inputs, committed expected output, a `failed/` directory, a documented update
step, and a review of the resulting diff. It does **not** use terminal
screendumps. Screendumps need a GUI-capable terminal Vim, a fixed 75x20
screen, and Vim's `term_dumpdiff()` tooling. Group-name dumps are enough to
catch highlighting and fold regressions here, and they stay independent of
colorschemes and window size.

## Contributing PL/SQL tests upstream

The owner plans to submit `syntax/plsql.vim` and `ftplugin/plsql.vim` to Vim
around 2027-01-31. Vim already ships an older copy of this syntax file and
currently has no `runtime/syntax/testdir/input/plsql*` files.

A practical upstream pull request would include:

- `runtime/syntax/plsql.vim`
- `runtime/ftplugin/plsql.vim`
- `runtime/syntax/testdir/input/plsql.pls` or `plsql.sql`, copied from
  `test/plsql.pls`
- extra cases named `plsql_update.sql`, `plsql_update_non_dml.sql`,
  `plsql_with.sql`, and `plsql_select_fold.sql`
- optional `VIM_TEST_SETUP` lines or `input/setup/plsql.vim` if a dump needs
  `g:plsql_fold` or `g:plsql_legacy_sql_keywords`
- screendumps generated in a Vim checkout with `make test` from
  `runtime/syntax`, then moved from `testdir/failed/` to `testdir/dumps/`

Until that submission, this suite remains the regression check for the GitHub
repository. The group-name dumps here are not a substitute for upstream
screendumps; they are the lighter check that can run without Vim's testdir
machinery.
