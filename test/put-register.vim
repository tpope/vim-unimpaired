" Run with: vim -Nu NONE -n -es -S test/put-register.vim
set nocompatible
let s:root = fnamemodify(expand('<sfile>:p'), ':h:h')
execute 'set runtimepath^=' . fnameescape(s:root)
runtime plugin/unimpaired.vim

let s:payload = ["one\npart", 'two']
for s:keys in ['[p', ']p']
  enew!
  call setline(1, ['base'])
  call setreg('a', s:payload, 'v')
  execute 'normal gg0"a' . s:keys
  call assert_equal(s:payload, getreg('a', 0, 1), s:keys . ' register contents')
  call assert_equal('v', getregtype('a'), s:keys . ' register type')
  let s:expected = s:keys ==# '[p' ? s:payload + ['base'] : ['base'] + s:payload
  call assert_equal(s:expected, getline(1, '$'), s:keys . ' pasted lines')
endfor

" Read-only registers temporarily use the unnamed register for the put.
enew!
file unimpaired-test-buffer
call setline(1, 'base')
call setreg('"', s:payload, 'v')
normal gg0"%]p
call assert_equal(['base', 'unimpaired-test-buffer'], getline(1, '$'))
call assert_equal(s:payload, getreg('"', 0, 1))
call assert_equal('v', getregtype('"'))

if !empty(v:errors)
  for s:error in v:errors
    echomsg s:error
  endfor
  cquit
endif
qa!
