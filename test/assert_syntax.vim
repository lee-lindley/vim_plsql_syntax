" Focused assertions for PL/SQL highlighting intent.
"
" Environment:
"   PLSQL_TEST_ROOT    repository root
"   PLSQL_TEST_OUTPUT  result log to write
"
" These checks sit beside the golden dumps: dumps catch any group change,
" while this script states the intended behavior of the PR #6/#7 cases and
" of ftplugin/plsql.vim.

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

  " Multi-line UPDATE / MERGE ... SET at column 0 is SQL, not SQL*Plus.
  let l:lnum = 1
  while l:lnum <= line('$')
    let l:text = getline(l:lnum)
    if l:text =~# '^SET\>'
      if l:text =~# '^\cSET\s\+\(SERVEROUTPUT\|LINESIZE\|DEFINE\|COLSEP\|SQLPROMPT\|MARKUP\|TIMING\)\>'
        call s:AssertSqlPlusSet(l:lnum, a:mode, l:tag)
      elseif l:text =~# '^\cSET\s\+\(TRANSACTION\|CONSTRAINTS\|ROLE\)\>'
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
