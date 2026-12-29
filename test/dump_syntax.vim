" Headless dump of syntax groups for one PL/SQL test input.
"
" Environment:
"   PLSQL_TEST_ROOT    repository root
"   PLSQL_TEST_INPUT   input file to highlight
"   PLSQL_TEST_OUTPUT  dump file to write
"   PLSQL_TEST_MODE    default | fold | legacy
"
" Invoked as:
"   vim -N -u NONE -n -es -S test/dump_syntax.vim

let g:plsql_test_root = $PLSQL_TEST_ROOT
let s:input = $PLSQL_TEST_INPUT
let s:output = $PLSQL_TEST_OUTPUT
let g:plsql_test_mode = $PLSQL_TEST_MODE

if g:plsql_test_root ==# '' || s:input ==# '' || s:output ==# '' || g:plsql_test_mode ==# ''
  call writefile(['dump_syntax.vim: missing PLSQL_TEST_* environment variables'], '/dev/stderr')
  cquit 2
endif

execute 'source ' . fnameescape(g:plsql_test_root . '/test/common.vim')

try
  call PlsqlTestOpen(s:input, g:plsql_test_mode)
  if g:plsql_test_mode ==# 'fold' && &l:foldmethod !=# 'syntax'
    throw 'fold mode requires foldmethod=syntax from ftplugin/plsql.vim, got ' . &l:foldmethod
  endif
  let s:dump = PlsqlTestWriteDump(s:input, g:plsql_test_mode)
  call writefile(s:dump, s:output, 'b')
catch
  call writefile(['dump_syntax.vim: ' . v:exception], s:output . '.err', 'b')
  cquit 1
endtry

qa!
