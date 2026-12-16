nnoremap <space>s :w<CR>
nnoremap <space>q :q<CR>
nnoremap <space>u u<CR>
nnoremap <C-b> :botright vnew <Bar> :terminal<CR>
nnoremap <C-Right> :TmuxNavigateRight<cr>
nnoremap <C-Left> :TmuxNavigateLeft<cr>
nnoremap <C-Down> :TmuxNavigateDown<cr>
nnoremap <C-Up> :TmuxNavigateUp<cr>
nnoremap <space>a :NvimTreeToggle<CR>

" Tab / Shift-Tab: moverse por las opciones del autocompletado
inoremap <silent><expr> <Tab>
      \ coc#pum#visible() ? coc#pum#next(1) :
      \ coc#expandableOrJumpable() ? "\<C-r>=coc#rpc#request('doKeymap', ['snippets-expand-jump',''])\<CR>" :
      \ "\<Tab>"
inoremap <silent><expr> <S-Tab> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
" Enter: confirmar la opcion seleccionada (si no hay menu, Enter normal)
inoremap <silent><expr> <CR>
      \ coc#pum#visible() ? coc#pum#confirm() :
      \ "\<C-g>u\<CR>\<C-r>=coc#on_enter()\<CR>"
" Ctrl-Espacio: forzar que aparezca el autocompletado
inoremap <silent><expr> <C-Space> coc#refresh()
