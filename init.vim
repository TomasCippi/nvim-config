" Configuracion
set title " Show file name in terminal
set number " Muestra el numero de lineas
set relativenumber "  Numeros del costado
set mouse=a " Permite la integracion del mouse
set nowrap " No divide la linea si es muy larga
set cursorline " Resalta la linea actual
set encoding=UTF-8 " Codificacion 
set termguicolors

" Configurar el tamaño de la tabulación en 4 espacios
set tabstop=4
set shiftwidth=4
set expandtab
set smartindent
set autoindent

autocmd FileType html command! -buffer OpenInBrowser lua vim.ui.open(vim.fn.expand('%:p'))
autocmd BufRead,BufNewFile *.astro setfiletype astro

" Rutas de los otros archivos (stdpath funciona en Linux, macOS y Windows)
let s:config = stdpath('config')
execute 'source ' . fnameescape(s:config . '/nnoremap.vim')

" Si falta vim-plug lo descarga solo
let s:plug_path = stdpath('data') . '/site/autoload/plug.vim'
if empty(glob(s:plug_path))
  echo 'Descargando vim-plug...'
  silent execute '!curl -fsLo ' . shellescape(s:plug_path) . ' --create-dirs '
        \ . 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  execute 'source ' . fnameescape(s:plug_path)
endif

execute 'source ' . fnameescape(s:config . '/pluggins.vim')

" Si faltan plugins los instala antes de cargarlos (solo pasa la primera vez)
if !empty(filter(values(g:plugs), '!isdirectory(v:val.dir)'))
  PlugInstall --sync
  if &filetype ==# 'vim-plug' | close | endif
endif
execute 'source ' . fnameescape(s:config . '/pluggins-config.vim')
