if exists("g:loaded_gc") || &cp
	finish
endif
let g:loaded_gc = 1

let g:gc_unlist_age = get(g:, 'gc_unlist_age', 1)
let g:gc_delete_age = get(g:, 'gc_delete_age', 3)

command GC ls! h | call feedkeys(':bd '
			\..getbufinfo({'buflisted': 1})
			\->filter('empty(v:val.windows) && !v:val.changed')
			\->map('v:val.bufnr')
			\->join(' '))

augroup gc
	autocmd!
	autocmd BufModifiedSet,BufWrite,TermOpen * let b:gc = 0
	autocmd TermClose * let b:gc = 1
	autocmd BufNew * call s:gc()
augroup END

function s:gc()
	if get(g:, 'SessionLoad', 0)
		return
	endif
	let garbage = getbufinfo({'buflisted': 1})
		\->filter({i,v -> empty(v.windows) && !v.changed
			\ && index(
			\	['', 'terminal'],
			\	getbufvar(v.bufnr, '&buftype')) >= 0
			\ && get(v.variables, 'gc', 1)})
		\->sort({a,b -> a.lastused < b.lastused ? 1 : -1})
		\->filter({i -> i >= g:gc_unlist_age})
		\->foreach('call setbufvar(v:val.bufnr, "&buflisted", 0)')
		\->filter({i,v -> getbufvar(v.bufnr, '&buflisted')
			\ && i >= g:gc_delete_age - g:gc_unlist_age})
		\->map('v:val.bufnr')
		\->join(' ')
	if !empty(garbage)
		exec 'silent bdelete' garbage
	endif
endfunction
