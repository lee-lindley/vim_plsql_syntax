" Focused assertions for PL/SQL highlighting intent.
"
" Environment:
"   PLSQL_TEST_ROOT    repository root
"   PLSQL_TEST_OUTPUT  result log to write
"
" These checks sit beside the golden dumps: dumps catch any group change,
" while this script states the intended behavior of the PR #6/#7/#9 SET cases
" and of ftplugin/plsql.vim.

let g:plsql_test_root = $PLSQL_TEST_ROOT
let s:output = $PLSQL_TEST_OUTPUT

if g:plsql_test_root ==# '' || s:output ==# ''
  cquit 2
endif

execute 'source ' . fnameescape(g:plsql_test_root . '/test/common.vim')

let s:failures = []
let s:passes = 0

function! s:Fail(msg) abort
  call add(s:failures, a:msg)
endfunction

function! s:Pass() abort
  let s:passes += 1
endfunction

function! s:ExpectEq(actual, expected, msg) abort
  if a:actual ==# a:expected
    call s:Pass()
  else
    call s:Fail(printf('%s: expected %s, got %s', a:msg, string(a:expected), string(a:actual)))
  endif
endfunction

function! s:ExpectTrue(cond, msg) abort
  if a:cond
    call s:Pass()
  else
    call s:Fail(a:msg)
  endif
endfunction

function! s:FindLine(pattern) abort
  let l:save = getpos('.')
  call cursor(1, 1)
  let l:lnum = search(a:pattern, 'cW')
  call setpos('.', l:save)
  return l:lnum
endfunction

function! s:GroupOnMatch(lnum, pattern) abort
  let l:line = getline(a:lnum)
  let l:idx = match(l:line, a:pattern)
  if l:idx < 0
    return ''
  endif
  return PlsqlTestSynName(a:lnum, l:idx + 1)
endfunction

function! s:LineHasGroup(lnum, name) abort
  let l:line = getline(a:lnum)
  let l:col = 1
  let l:last = strlen(l:line)
  while l:col <= l:last
    if l:line[l:col - 1] !~# "[ \t\r]" && PlsqlTestSynName(a:lnum, l:col) ==# a:name
      return 1
    endif
    let l:col += 1
  endwhile
  return 0
endfunction

function! s:BufferHasGroup(name) abort
  let l:lnum = 1
  while l:lnum <= line('$')
    if s:LineHasGroup(l:lnum, a:name)
      return 1
    endif
    let l:lnum += 1
  endwhile
  return 0
endfunction

function! s:FirstNonBlankGroup(lnum) abort
  let l:line = getline(a:lnum)
  let l:col = 1
  let l:last = strlen(l:line)
  while l:col <= l:last
    if l:line[l:col - 1] !~# "[ \t\r]"
      return PlsqlTestSynName(a:lnum, l:col)
    endif
    let l:col += 1
  endwhile
  return ''
endfunction

function! s:SqlKeywordGroup(mode) abort
  " Legacy mode reclassifies many SQL words as plsqlSQLKeyword.
  return a:mode ==# 'legacy' ? 'plsqlSQLKeyword' : 'plsqlReserved'
endfunction

function! s:AssertSqlSetNotSqlPlus(lnum, mode, label) abort
  call s:ExpectTrue(a:lnum > 0, a:label . ': line not found')
  if a:lnum <= 0
    return
  endif
  let l:group = s:FirstNonBlankGroup(a:lnum)
  call s:ExpectTrue(l:group !=# 'plsqlSqlPlusCommand',
        \ printf('%s line %d: SQL SET must not be plsqlSqlPlusCommand (got %s): %s',
        \ a:label, a:lnum, l:group, getline(a:lnum)))
  let l:set_group = s:GroupOnMatch(a:lnum, '\c\<SET\>')
  " SET is plsqlReserved by default. Legacy mode usually reclassifies it as
  " plsqlSQLKeyword, except when it is part of the WHEN MATCHED THEN UPDATE SET
  " reserved match, which can span the following line.
  let l:ok = l:set_group ==# 'plsqlReserved' || (a:mode ==# 'legacy' && l:set_group ==# 'plsqlSQLKeyword')
  call s:ExpectTrue(l:ok,
        \ printf('%s line %d: SET should stay a SQL keyword group, got %s', a:label, a:lnum, l:set_group))
endfunction

function! s:AssertSqlPlusSet(lnum, mode, label) abort
  call s:ExpectTrue(a:lnum > 0, a:label . ': line not found')
  if a:lnum <= 0
    return
  endif
  if a:mode ==# 'legacy'
    " Pre-existing interaction: legacy plsqlSQLKeyword items override the
    " SQL*Plus SET region, so the line is highlighted as ordinary SQL tokens.
    " Golden dumps lock that behavior; default and fold modes still require
    " the SQL*Plus command group.
    call s:ExpectEq(s:GroupOnMatch(a:lnum, '\c\<SET\>'), 'plsqlSQLKeyword',
          \ printf('%s line %d: legacy SQL*Plus SET currently highlights SET as plsqlSQLKeyword: %s',
          \ a:label, a:lnum, getline(a:lnum)))
    call s:ExpectTrue(s:FirstNonBlankGroup(a:lnum) !=# 'plsqlUpdate',
          \ printf('%s line %d: SQL*Plus SET must not be swallowed by plsqlUpdate', a:label, a:lnum))
  else
    call s:ExpectEq(s:FirstNonBlankGroup(a:lnum), 'plsqlSqlPlusCommand',
          \ printf('%s line %d: SQL*Plus SET should be plsqlSqlPlusCommand: %s',
          \ a:label, a:lnum, getline(a:lnum)))
  endif
endfunction

function! s:SqlPlusSetKeywordPattern() abort
  " Documented SQL*Plus SET variables and abbreviations from Oracle's
  " SET System Variable Summary. Kept in sync with syntax/plsql.vim.
  return 'APPI\%[NFO]\|ARRAY\%[SIZE]\|AUTO\%[COMMIT]\|AUTOP\%[RINT]\|AUTORECOVERY\|'
        \ . 'AUTOT\%[RACE]\|BLO\%[CKTERMINATOR]\|CMDS\%[EP]\|COLINVI\%[SIBLE]\|COLSEP\|'
        \ . 'CON\%[CAT]\|COPYC\%[OMMIT]\|COPYTYPECHECK\|DEF\%[INE]\|DESCRIBE\|'
        \ . 'ECHO\|EDITF\%[ILE]\|EMB\%[EDDED]\|ERRORDETAILS\|ERRORL\%[OGGING]\|'
        \ . 'ESC\%[APE]\|ESCCHAR\|EXITC\%[OMMIT]\|FEED\%[BACK]\|FLAGGER\|'
        \ . 'FLU\%[SH]\|HEA\%[DING]\|HEADS\%[EP]\|HIST\%[ORY]\|INSTANCE\|'
        \ . 'JSONPRINT\|LIN\%[ESIZE]\|LOBOF\%[FSET]\|LOBPREFETCH\|LOGSOURCE\|'
        \ . 'LONG\|LONGC\%[HUNKSIZE]\|MARK\%[UP]\|NEWP\%[AGE]\|NULL\|'
        \ . 'NUMF\%[ORMAT]\|NUM\%[WIDTH]\|PAGES\%[IZE]\|PAU\%[SE]\|RECSEP\|'
        \ . 'RECSEPCHAR\|ROWLIMIT\|ROWPREFETCH\|SECUREDCOL\|SERVEROUT\%[PUT]\|'
        \ . 'SHIFT\%[INOUT]\|SHOW\%[MODE]\|SQLBL\%[ANKLINES]\|SQLC\%[ASE]\|SQLCO\%[NTINUE]\|'
        \ . 'SQLN\%[UMBER]\|SQLPLUSCOMPAT\%[IBILITY]\|SQLPRE\%[FIX]\|SQLP\%[ROMPT]\|SQLT\%[ERMINATOR]\|'
        \ . 'STATEMENTC\%[ACHE]\|SUF\%[FIX]\|TAB\|TERM\%[OUT]\|TI\%[ME]\|'
        \ . 'TIMI\%[NG]\|TRIM\%[OUT]\|TRIMS\%[POOL]\|UND\%[ERLINE]\|VER\%[IFY]\|'
        \ . 'WRA\%[P]\|XMLOPT\%[IMIZATIONCHECK]\|XQUERY'
endfunction

function! s:IsExpectedSetException(text) abort
  " Known remaining misses: assignment-looking SQL*Plus SET, substitution
  " variables, and unknown settings. Do not record the current highlighting
  " of these lines as the intended result.
  return a:text =~# '\c^\s*SET\s\+NULL\s*='
        \ || a:text =~# '\c^\s*SET\s\+COLSEP\s*='
        \ || a:text =~# '\c^\s*SET\s\+&'
        \ || a:text =~# '\c^\s*SET\s\+NOTASETTING\>'
endfunction

function! s:IsDocumentedSqlPlusSet(text) abort
  if s:IsExpectedSetException(a:text)
    return 0
  endif
  " Group the alternation so \< and \> apply to every variable, matching
  " syntax/plsql.vim. Without the group, Vim applies \< only to the first
  " branch and \> only to the last, and middle branches match inside words.
  if a:text !~# '\c^\s*SET\>\s\+\<\(' . s:SqlPlusSetKeywordPattern() . '\)\>'
    return 0
  endif
  " A column named like a setting is SQL when assigned a value.
  if a:text =~# '\c^\s*SET\>\s\+\S\+\s*='
    return 0
  endif
  return 1
endfunction

function! s:AssertLineIsStringNotSqlPlus(lnum, pattern, label) abort
  call s:ExpectTrue(a:lnum > 0, a:label . ': line not found')
  if a:lnum <= 0
    return
  endif
  call s:ExpectTrue(!s:LineHasGroup(a:lnum, 'plsqlSqlPlusCommand'),
        \ printf('%s line %d: quoted SQL*Plus-looking text must not be plsqlSqlPlusCommand: %s',
        \ a:label, a:lnum, getline(a:lnum)))
  call s:ExpectTrue(!s:LineHasGroup(a:lnum, 'plsqlSqlPlusRunFile'),
        \ printf('%s line %d: quoted SQL*Plus-looking text must not be plsqlSqlPlusRunFile: %s',
        \ a:label, a:lnum, getline(a:lnum)))
  call s:ExpectTrue(!s:LineHasGroup(a:lnum, 'plsqlSqlPlusCommentL'),
        \ printf('%s line %d: quoted SQL*Plus-looking text must not be plsqlSqlPlusCommentL: %s',
        \ a:label, a:lnum, getline(a:lnum)))
  let l:group = s:GroupOnMatch(a:lnum, a:pattern)
  call s:ExpectEq(l:group, 'plsqlStringLiteral',
        \ printf('%s line %d: %s should be plsqlStringLiteral (got %s): %s',
        \ a:label, a:lnum, a:pattern, l:group, getline(a:lnum)))
endfunction

function! s:AssertFollowingStillHighlighted(lnum, pattern, expected, label) abort
  call s:ExpectTrue(a:lnum > 0, a:label . ': line not found')
  if a:lnum <= 0
    return
  endif
  let l:group = s:GroupOnMatch(a:lnum, a:pattern)
  call s:ExpectEq(l:group, a:expected,
        \ printf('%s line %d: %s should be %s after a non-DML UPDATE (got %s): %s',
        \ a:label, a:lnum, a:pattern, a:expected, l:group, getline(a:lnum)))
endfunction

function! s:CheckUpdateCases(path, mode) abort
  call PlsqlTestOpen(a:path, a:mode)
  let l:tag = fnamemodify(a:path, ':t') . ' [' . a:mode . ']'

  call s:ExpectTrue(!s:BufferHasGroup('plsqlUpdate'),
        \ l:tag . ': plsqlUpdate must not appear; that region swallowed highlighting after non-DML UPDATE')

  " Multi-line UPDATE / MERGE ... SET is SQL, not SQL*Plus. Skip quoted-string
  " continuation lines and the documented expected SET exceptions.
  let l:lnum = 1
  while l:lnum <= line('$')
    let l:text = getline(l:lnum)
    if l:text =~# '^\s*SET\>'
          \ && s:FirstNonBlankGroup(l:lnum) !=# 'plsqlStringLiteral'
          \ && !s:IsExpectedSetException(l:text)
      let l:next = l:lnum < line('$') ? getline(l:lnum + 1) : ''
      if s:IsDocumentedSqlPlusSet(l:text) && l:next !~# '^\s*='
        if a:mode ==# 'legacy' && l:text =~# '^\s\+SET\>'
          " Legacy mode keeps the historical column-0 SQL*Plus SET rule.
        else
          call s:AssertSqlPlusSet(l:lnum, a:mode, l:tag)
        endif
      elseif l:text =~# '^\c\s*SET\s\+\(TRANSACTION\|CONSTRAINTS\|ROLE\)\>'
        call s:AssertSqlSetNotSqlPlus(l:lnum, a:mode, l:tag . ' SQL SET')
      else
        call s:AssertSqlSetNotSqlPlus(l:lnum, a:mode, l:tag . ' UPDATE/MERGE SET')
      endif
    endif
    let l:lnum += 1
  endwhile

  " SQL*Plus SET commands from the SET regression file, including lowercase.
  if fnamemodify(a:path, ':t') ==# 'set.sql'
    call s:AssertSqlPlusSet(s:FindLine('^SET SERVEROUTPUT ON'), a:mode, l:tag)
    call s:AssertSqlPlusSet(s:FindLine('^SET LINESIZE 200'), a:mode, l:tag)
    call s:AssertSqlPlusSet(s:FindLine('^SET DEFINE OFF'), a:mode, l:tag)
    call s:AssertSqlPlusSet(s:FindLine('^set timing on'), a:mode, l:tag)
    call s:CheckSetSqlCases(a:mode, l:tag)

    if a:mode ==# 'fold'
      call s:ExpectEq(foldlevel(s:FindLine('^SET abc = xyz')), 1,
            \ l:tag . ': multi-line UPDATE ... SET should fold the assignment list')
    endif
  endif

  if fnamemodify(a:path, ':t') ==# 'update_non_dml.sql'
    " Non-DML UPDATE must not swallow the rest of the statement or file.
    call s:AssertFollowingStillHighlighted(
          \ s:FindLine('^GRANT UPDATE ON my_table TO test_user'),
          \ '\c\<ON\>', s:SqlKeywordGroup(a:mode), l:tag)
    call s:AssertFollowingStillHighlighted(
          \ s:FindLine('^AUDIT UPDATE ON my_table;'),
          \ '\c\<ON\>', s:SqlKeywordGroup(a:mode), l:tag)
    call s:AssertFollowingStillHighlighted(
          \ s:FindLine('FOR UPDATE SKIP LOCKED;'),
          \ '\c\<SKIP\>', 'plsqlKeyword', l:tag)
    call s:AssertFollowingStillHighlighted(
          \ s:FindLine('^BEFORE UPDATE ON my_table FOR EACH ROW'),
          \ '\c\<ON\>', s:SqlKeywordGroup(a:mode), l:tag)
    call s:AssertFollowingStillHighlighted(
          \ s:FindLine('^SELECT abc FROM my_table WHERE abc = 1;'),
          \ '\c\<SELECT\>', s:SqlKeywordGroup(a:mode),
          \ l:tag . ' last statement')

    if a:mode ==# 'fold'
      let l:last = line('$')
      call s:ExpectEq(foldlevel(l:last), 0,
            \ l:tag . ': last line foldlevel should be 0; a swallowed region often keeps the rest of the file folded')
      call s:ExpectEq(foldlevel(s:FindLine('^GRANT UPDATE ON my_table TO test_user')), 0,
            \ l:tag . ': GRANT UPDATE should not sit inside an UPDATE fold')
    endif
  endif

  if fnamemodify(a:path, ':t') ==# 'update.sql'
    call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET abc = xyz'), a:mode, l:tag)
    call s:AssertSqlSetNotSqlPlus(s:FindLine('^WHEN MATCHED THEN UPDATE SET'), a:mode, l:tag)
    call s:AssertFollowingStillHighlighted(
          \ s:FindLine('^UPDATE my_table$'),
          \ '\c\<UPDATE\>', s:SqlKeywordGroup(a:mode),
          \ l:tag)
  endif
endfunction

function! s:CheckSetSqlCases(mode, tag) abort
  " Indented and lowercase SQL*Plus SET is SQL*Plus in regular mode.
  if a:mode !=# 'legacy'
    call s:AssertSqlPlusSet(s:FindLine('^ SET LINESIZE 200'), a:mode, a:tag . ' indented LINESIZE')
    call s:AssertSqlPlusSet(s:FindLine('^  SET DEFINE OFF'), a:mode, a:tag . ' indented DEFINE')
    call s:AssertSqlPlusSet(s:FindLine('^\tSET SQLPROMPT'), a:mode, a:tag . ' tab-indented SQLPROMPT')
    call s:AssertSqlPlusSet(s:FindLine('^\t\t\tset timing on'), a:mode, a:tag . ' indented lowercase timing')
    call s:AssertSqlPlusSet(s:FindLine('^SET pages 0$'), a:mode, a:tag . ' PAGES abbreviation')
    call s:AssertSqlPlusSet(s:FindLine('^SET pagesize 0$'), a:mode, a:tag . ' PAGESIZE')
    call s:AssertSqlPlusSet(s:FindLine('^SET serverout on$'), a:mode, a:tag . ' SERVEROUT abbreviation')
    call s:AssertSqlPlusSet(s:FindLine('^  SET SERVEROUTPUT ON$'), a:mode, a:tag . ' indented SERVEROUTPUT')
    call s:AssertSqlPlusSet(s:FindLine('^\tset timing on$'), a:mode, a:tag . ' tab lowercase timing')
  endif

  " Timon's SQL SET cases must not be SQL*Plus.
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET TRANSACTION READ ONLY;'), a:mode, a:tag . ' SET TRANSACTION')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET CONSTRAINT ALL IMMEDIATE;'), a:mode, a:tag . ' SET CONSTRAINT')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET CONSTRAINTS ALL DEFERRED;'), a:mode, a:tag . ' SET CONSTRAINTS')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET ROLE role_name;'), a:mode, a:tag . ' SET ROLE')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET UNUSED COLUMN abc'), a:mode, a:tag . ' SET UNUSED')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET NLS_DATE_FORMAT'), a:mode, a:tag . ' SET NLS_DATE_FORMAT')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET TIME_ZONE'), a:mode, a:tag . ' SET TIME_ZONE')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET order1$'), a:mode, a:tag . ' SET order1')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET is_cycle TO'), a:mode, a:tag . ' SET is_cycle')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET my_ts_set$'), a:mode, a:tag . ' SET my_ts_set')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET  TRANSACTION READ ONLY;'), a:mode, a:tag . ' SET TRANSACTION trailing space')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET  abc = xyz'), a:mode, a:tag . ' UPDATE SET trailing space')

  " Bare SET with trailing whitespace, and a column named like a setting.
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET   $'), a:mode, a:tag . ' bare SET trailing whitespace')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET time = SYSDATE'), a:mode, a:tag . ' SET time = SYSDATE')
  call s:AssertSqlSetNotSqlPlus(s:FindLine('^SET time$'), a:mode, a:tag . ' SET time newline assign')

  " Expected exceptions are listed in set.sql; they are not asserted as
  " intended SQL*Plus highlighting: SET NULL =, SET COLSEP =, SET &var ON,
  " unknown settings.

  " Quoted strings: SQL*Plus-looking text must stay a string literal.
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("'SET serveroutput on'"), '\cSET serveroutput on', a:tag . ' quoted SET serveroutput')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("'PROMPT hello'"), '\cPROMPT hello', a:tag . ' quoted PROMPT')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("'@script.sql'"), '@script\.sql', a:tag . ' quoted @script')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("'DEFINE x = 1'"), '\cDEFINE x = 1', a:tag . ' quoted DEFINE')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("'REM note'"), '\cREM note', a:tag . ' quoted REM')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("'WHENEVER SQLERROR EXIT'"), '\cWHENEVER SQLERROR EXIT', a:tag . ' quoted WHENEVER')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("'SET pagesize 0'"), '\cSET pagesize 0', a:tag . ' quoted SET pagesize')

  call s:AssertLineIsStringNotSqlPlus(s:FindLine("q'\\[SET serveroutput on\\]'"), '\cSET serveroutput on', a:tag . ' q-quote SET serveroutput')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("q'{PROMPT hello}'"), '\cPROMPT hello', a:tag . ' q-quote PROMPT')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("q'\\[@script\\.sql\\]'"), '@script\.sql', a:tag . ' q-quote @script')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("q'{DEFINE x = 1}'"), '\cDEFINE x = 1', a:tag . ' q-quote DEFINE')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("q'\\[REM note\\]'"), '\cREM note', a:tag . ' q-quote REM')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("q'{WHENEVER SQLERROR EXIT}'"), '\cWHENEVER SQLERROR EXIT', a:tag . ' q-quote WHENEVER')
  call s:AssertLineIsStringNotSqlPlus(s:FindLine("q'\\[SET pagesize 0\\]'"), '\cSET pagesize 0', a:tag . ' q-quote SET pagesize')

  " Multi-line strings: continuation lines that start with SQL*Plus commands.
  for s:item in [
        \ ['^SET pages 0$', 'upd_prefix'],
        \ ['^PROMPT upd_prompt$', 'upd_prefix'],
        \ ['^@upd_script\.sql$', 'upd_prefix'],
        \ ['^DEFINE x = 1$', 'upd_prefix'],
        \ ['^REM upd_note$', 'upd_prefix'],
        \ ['^WHENEVER SQLERROR EXIT$', 'upd_prefix'],
        \ ['^SET pagesize 0$', 'upd_prefix'],
        \ ['^    SET pages 0$', 'upd_prefix'],
        \ ['^SET pages 0$', 'upd_q_prefix'],
        \ ['^PROMPT upd_q_prompt$', 'upd_q_prefix'],
        \ ['^@upd_q_script\.sql$', 'upd_q_prefix'],
        \ ['^    SET pagesize 0$', 'upd_q_prefix'],
        \ ['^SET pages 0$', 'ins_prefix'],
        \ ['^PROMPT ins_prompt$', 'ins_prefix'],
        \ ['^@ins_script\.sql$', 'ins_prefix'],
        \ ['^SET pages 0$', 'ins_q_prefix'],
        \ ['^PROMPT ins_q_prompt$', 'ins_q_prefix'],
        \ ['^@ins_q_script\.sql$', 'ins_q_prefix'],
        \ ['^    PROMPT ins_q_indented$', 'ins_q_prefix'],
        \ ['^SET pages 0$', 'sel_prefix'],
        \ ['^PROMPT sel_prompt$', 'sel_prefix'],
        \ ['^@sel_script\.sql$', 'sel_prefix'],
        \ ['^    SET pages 0$', 'sel_prefix'],
        \ ['^SET pages 0$', 'sel_q_prefix'],
        \ ['^PROMPT sel_q_prompt$', 'sel_q_prefix'],
        \ ['^@sel_q_script\.sql$', 'sel_q_prefix'],
        \ ['^SET pages 0$', 'pls_prefix'],
        \ ['^PROMPT pls_prompt$', 'pls_prefix'],
        \ ['^@pls_script\.sql$', 'pls_prefix'],
        \ ['^    SET pages 0$', 'pls_prefix'],
        \ ['^SET pages 0$', 'pls_q_prefix'],
        \ ['^PROMPT pls_q_prompt$', 'pls_q_prefix'],
        \ ['^@pls_q_script\.sql$', 'pls_q_prefix'],
        \ ['^SET pages 0$', 'imm_prefix'],
        \ ['^PROMPT imm_prompt$', 'imm_prefix'],
        \ ['^@imm_script\.sql$', 'imm_prefix'],
        \ ['^SET pages 0$', 'imm_q_prefix'],
        \ ['^PROMPT imm_q_prompt$', 'imm_q_prefix'],
        \ ['^@imm_q_script\.sql$', 'imm_q_prefix'],
        \ ['^    SET pagesize 0$', 'imm_q_prefix'],
        \ ]
    let l:lnum = s:FindLineAfterPrefix(s:item[0], s:item[1])
    call s:AssertLineIsStringNotSqlPlus(l:lnum, '\S', a:tag . ' multi-line string ' . s:item[1] . ' / ' . s:item[0])
  endfor
endfunction

function! s:FindLineAfterPrefix(pattern, prefix) abort
  let l:save = getpos('.')
  call cursor(1, 1)
  let l:start = search(a:prefix, 'cW')
  let l:lnum = 0
  if l:start > 0
    call cursor(l:start, 1)
    let l:lnum = search(a:pattern, 'cW')
  endif
  call setpos('.', l:save)
  return l:lnum
endfunction

function! s:CheckFtplugin() abort
  call PlsqlTestResetOptions()
  enew
  let l:cms_before = &l:commentstring
  setlocal filetype=plsql
  call s:ExpectEq(&l:commentstring, '-- %s', 'ftplugin sets commentstring to -- %s')
  call s:ExpectTrue(exists('b:undo_ftplugin'), 'ftplugin defines b:undo_ftplugin')
  if exists('b:undo_ftplugin')
    execute b:undo_ftplugin
    call s:ExpectEq(&l:commentstring, l:cms_before, 'b:undo_ftplugin restores commentstring')
  endif

  " Fold mode: ftplugin, not the syntax file, turns on syntax folding.
  let g:plsql_fold = 1
  enew
  let l:cms_before = &l:commentstring
  let l:fdm_before = &l:foldmethod
  setlocal filetype=plsql
  call s:ExpectEq(&l:foldmethod, 'syntax', 'ftplugin sets foldmethod=syntax when g:plsql_fold=1')
  call s:ExpectEq(&l:commentstring, '-- %s', 'ftplugin still sets commentstring in fold mode')
  call s:ExpectTrue(exists('b:undo_ftplugin'), 'ftplugin defines b:undo_ftplugin in fold mode')
  if exists('b:undo_ftplugin')
    execute b:undo_ftplugin
    call s:ExpectEq(&l:foldmethod, l:fdm_before, 'b:undo_ftplugin restores foldmethod')
    call s:ExpectEq(&l:commentstring, l:cms_before, 'b:undo_ftplugin restores commentstring in fold mode')
  endif
  unlet! g:plsql_fold
endfunction

try
  let s:test_dir = g:plsql_test_root . '/test'
  for s:mode in ['default', 'fold', 'legacy']
    call s:CheckUpdateCases(s:test_dir . '/update.sql', s:mode)
    call s:CheckUpdateCases(s:test_dir . '/update_non_dml.sql', s:mode)
    call s:CheckUpdateCases(s:test_dir . '/set.sql', s:mode)
  endfor
  call s:CheckFtplugin()
catch
  call s:Fail('assert_syntax.vim exception: ' . v:exception . ' @ ' . v:throwpoint)
endtry

let s:log = []
call add(s:log, printf('assertions passed: %d', s:passes))
call add(s:log, printf('assertions failed: %d', len(s:failures)))
for s:msg in s:failures
  call add(s:log, 'FAIL: ' . s:msg)
endfor
call writefile(s:log, s:output, 'b')

if !empty(s:failures)
  cquit 1
endif
qa!
