" Shared helpers for the PL/SQL syntax regression suite.
" Loaded by dump_syntax.vim and assert_syntax.vim.
"
" Callers must set:
"   g:plsql_test_root   absolute path of the repository root
"   g:plsql_test_mode   default | fold | legacy

if exists('g:plsql_test_common_loaded')
  finish
endif
let g:plsql_test_common_loaded = 1

set nocompatible
set encoding=utf-8
scriptencoding utf-8
set fileformat=unix
set fileformats=unix
set noswapfile
set nobackup
set noundofile
set nomodeline
set belloff=all
set shortmess+=F

" Keep the suite independent of the user's runtime, colorscheme, and the
" plsql.vim that may already ship in $VIMRUNTIME.
let s:root = g:plsql_test_root
execute 'set runtimepath^=' . fnameescape(s:root)
execute 'set runtimepath^=' . fnameescape(s:root)
syntax on
filetype plugin on

function! PlsqlTestResetOptions() abort
  unlet! g:plsql_fold
  unlet! g:plsql_legacy_sql_keywords
  unlet! g:plsql_disable_procedure_fold
  unlet! g:plsql_space_errors
  unlet! g:plsql_highlight_triggers
  unlet! g:plsql_bracket_error
endfunction

function! PlsqlTestApplyMode(mode) abort
  call PlsqlTestResetOptions()
  if a:mode ==# 'fold'
    let g:plsql_fold = 1
  elseif a:mode ==# 'legacy'
    let g:plsql_legacy_sql_keywords = 1
  elseif a:mode !=# 'default'
    throw 'unknown test mode: ' . a:mode
  endif
endfunction

function! PlsqlTestOpen(path, mode) abort
  call PlsqlTestApplyMode(a:mode)
  execute 'silent edit! ++ff=unix ' . fnameescape(a:path)
  setlocal filetype=plsql
  " Force a full parse so dumps do not depend on window height or lazy sync.
  syntax sync fromstart
  silent normal! G
  silent normal! gg
  redraw!
endfunction

function! PlsqlTestSynName(lnum, col) abort
  return synIDattr(synID(a:lnum, a:col, 0), 'name')
endfunction

function! PlsqlTestEscape(text) abort
  return substitute(a:text, '[{}\\]', '\\\0', 'g')
endfunction

" One dump line: optional foldlevel, then non-blank token runs with group names.
" Example:   3| SET{plsqlReserved} abc{plsqlIdentifier} ={plsqlOperator}
function! PlsqlTestDumpLine(lnum, with_fold) abort
  let l:line = getline(a:lnum)
  let l:last = strlen(l:line)
  let l:tokens = []
  let l:col = 1
  while l:col <= l:last
    let l:ch = l:line[l:col - 1]
    if l:ch =~# "[ \t\r]"
      let l:col += 1
      continue
    endif
    let l:start = l:col
    let l:name = PlsqlTestSynName(a:lnum, l:col)
    let l:col += 1
    while l:col <= l:last
      let l:ch = l:line[l:col - 1]
      if l:ch =~# "[ \t\r]"
        break
      endif
      if PlsqlTestSynName(a:lnum, l:col) !=# l:name
        break
      endif
      let l:col += 1
    endwhile
    let l:text = strpart(l:line, l:start - 1, l:col - l:start)
    if l:name ==# ''
      let l:name = 'NONE'
    endif
    call add(l:tokens, PlsqlTestEscape(l:text) . '{' . l:name . '}')
  endwhile
  if a:with_fold
    return printf('%4d| fold=%d| %s', a:lnum, foldlevel(a:lnum), join(l:tokens, ' '))
  endif
  return printf('%4d| %s', a:lnum, join(l:tokens, ' '))
endfunction

function! PlsqlTestWriteDump(path, mode) abort
  let l:with_fold = a:mode ==# 'fold'
  let l:out = []
  call add(l:out, '# PL/SQL syntax dump')
  call add(l:out, '# input: ' . fnamemodify(a:path, ':t'))
  call add(l:out, '# mode: ' . a:mode)
  call add(l:out, '# groups are syntax item names from synID(); colorschemes are not used')
  if l:with_fold
    call add(l:out, '# fold=N is foldlevel() with foldmethod=syntax from ftplugin/plsql.vim')
  endif
  let l:lnum = 1
  while l:lnum <= line('$')
    call add(l:out, PlsqlTestDumpLine(l:lnum, l:with_fold))
    let l:lnum += 1
  endwhile
  return l:out
endfunction
