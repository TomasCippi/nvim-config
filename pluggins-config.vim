colorscheme onedark
let g:lightline = {
      \ 'colorscheme': 'onedark',
      \ }

" Iconos de nerdtree personalizados
let g:WebDevIconsUnicodeDecorateFileNodesExtensionSymbols = {
      \ 'html': '󰌝',
      \ 'css': '󰌜',
      \ 'md': '󰋼',
      \ 'cs': '󰙱#',
      \ 'cc' : '󰙱++',
      \ 'c' : '󰙱',
      \ 'js': '',
      \ 'svg': '󰜡',
      \ 'png': '󰈟',
      \ 'jpg': '󰈟',
      \ }

let g:NERDTreeShowHidden = 1

let g:UltiSnipsEditSplit="vertical"
let g:UltiSnipsSnippetDirectories=["Snippets"]

let g:AutoPairs = {'(':')', '[':']', '{':'}', "'":"'", '"':'"', '`':'`'}

if has("termguicolors")
    " Para terminales con soporte de colores de terminal verdaderos
      hi Normal ctermbg=NONE guibg=NONE
else
    " Para terminales que no admiten colores de terminal verdaderos
      hi Normal ctermbg=NONE
endif

" Función para instalar extensiones de Coc
function! InstallCocLanguages()
  for plugin in [
        \ 'coc-flutter', 'coc-css', 'coc-clangd', 'coc-sh', 'coc-go',
        \ 'coc-html', 'coc-java', 'coc-tsserver', 'coc-json', 'coc-markdownlint',
        \ 'coc-phpls', 'coc-pyright', 'coc-rust-analyzer', 'coc-tailwindcss', 'coc-vetur'
        \ ]
    execute 'CocInstall ' . plugin
  endfor
endfunction

" Comando para ejecutarla manualmente desde Neovim
command! InstallCocAll call InstallCocLanguages()

" ---------------------------------------------------------------
" Autocompletado (coc): extensiones que se instalan solas al abrir nvim
" ---------------------------------------------------------------
let g:coc_global_extensions = [
      \ 'coc-rust-analyzer', '@yaegassy/coc-astro', 'coc-css', 'coc-html',
      \ 'coc-pyright', 'coc-tsserver', 'coc-json', 'coc-emmet',
      \ 'coc-snippets', 'coc-prettier', 'coc-toml', 'coc-yaml', 'coc-sh'
      \ ]

" UltiSnips por defecto usa <Tab> y le pisa el autocompletado.
" Los snippets ahora aparecen en el menu de coc (coc-snippets) y se expanden con Enter.
let g:UltiSnipsExpandTrigger = "<C-l>"
let g:UltiSnipsJumpForwardTrigger = "<C-j>"
let g:UltiSnipsJumpBackwardTrigger = "<C-k>"

" Prettier: <space>f formatea el archivo (con prettier o el formateador del lenguaje)
command! -nargs=0 Prettier :CocCommand prettier.forceFormatDocument
nnoremap <silent> <space>f :call CocActionAsync('format')<CR>

" ---------------------------------------------------------------
" Lineas de indentado, git y demas plugins en lua
" ---------------------------------------------------------------
lua << LUAEOF
-- Guias verticales en cada nivel de indentado + la del bloque actual resaltada
require("blink.indent").setup({
  blocked = { filetypes = { include_defaults = true, "nerdtree", "dbui", "dbout" } },
  static = { char = "│" },
  scope = { char = "│", highlights = { "BlinkIndentBlue", "BlinkIndentViolet", "BlinkIndentOrange" } },
})

-- Git: signos de agregado/modificado/borrado al costado de los numeros
require("gitsigns").setup({
  signs = {
    add          = { text = "┃" },
    change       = { text = "┃" },
    delete       = { text = "_" },
    topdelete    = { text = "‾" },
    changedelete = { text = "~" },
    untracked    = { text = "┆" },
  },
  on_attach = function(bufnr)
    local gs = require("gitsigns")
    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
    end
    map("]h", function() gs.nav_hunk("next") end, "Siguiente cambio")
    map("[h", function() gs.nav_hunk("prev") end, "Cambio anterior")
    map("<space>hp", gs.preview_hunk, "Ver el cambio (que habia antes)")
    map("<space>hr", gs.reset_hunk, "Deshacer el cambio")
    map("<space>hb", gs.blame_line, "Quien cambio la linea")
  end,
})
LUAEOF
set signcolumn=yes

" ---------------------------------------------------------------
" Bases de datos: al abrir un .db/.sqlite se abre el panel con las tablas
" ---------------------------------------------------------------
let g:db_ui_use_nerd_fonts = 1
let g:db_ui_auto_execute_table_helpers = 1

function! s:DBUISelect(pattern) abort
  if search(a:pattern, 'cw') > 0
    execute "normal \<Plug>(DBUI_SelectLine)"
  endif
endfunction

function! s:OpenSqliteFile(path) abort
  let l:name = fnamemodify(a:path, ':t:r')
  if type(get(g:, 'dbs')) != v:t_dict
    let g:dbs = {}
  endif
  let g:dbs[l:name] = 'sqlite:' . a:path
  " El archivo es binario: no lo mostramos, abrimos el panel de la base
  let l:buf = bufnr('%')
  enew
  execute 'silent! bwipeout! ' . l:buf
  call db_ui#reset_state()
  DBUI
  " Expandir la base y la lista de tablas
  call cursor(1, 1)
  call s:DBUISelect('\V ' . l:name . '\s\*\$')
  call s:DBUISelect('\V Tables')
endfunction

function! s:DeferOpenSqlite(path) abort
  call timer_start(0, {-> s:OpenSqliteFile(a:path)})
endfunction

augroup SqliteViewer
  autocmd!
  autocmd BufReadCmd *.db,*.sqlite,*.sqlite3,*.db3 call s:DeferOpenSqlite(expand('<afile>:p'))
augroup END
