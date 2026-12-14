set tabstop=3       " number of visual spaces per TAB
set softtabstop=3   " number of spaces in tab when editing
set expandtab       " tabs are spaces
set shiftwidth=3    " >> and << shift 3 spaces
set autoindent
set smartindent
filetype plugin indent on  " load filetype-specific indent files

set number          " show line numbers

set gdefault        " assume :s uses /g
set ignorecase      " ignore case in search patterns
set smartcase       " searches are case-sensitive if caps used
set incsearch       " search as characters are entered
set hlsearch        " highlight matches

set wildmenu        " visual autocomplete for command menu
set showmatch       " highlight matching [{()}]

set mouse=          " disable mouse

" move vertically by visual line
nnoremap j gj
nnoremap k gk
" alternatives to escape key
inoremap jk <Esc>
inoremap kj <Esc>
" Allows w!! to write the file using sudo
cmap w!! w !sudo tee >/dev/null %

" Live dangerously
set nowritebackup
set nobackup
set noswapfile

syntax enable

"
" Theme Settings
"
if has('termguicolors')
  set termguicolors
endif

" For dark version.
set background=dark

" Set contrast.
" This configuration option should be placed before `colorscheme gruvbox-material`.
" Available values: 'hard', 'medium'(default), 'soft'
let g:gruvbox_material_background = 'medium'

" For better performance
let g:gruvbox_material_better_performance = 1

" `material`: Carefully designed to have a soft contrast.
" `mix`: Color palette obtained by calculating the mean of the other two.
" `original`: The color palette used in the original gruvbox.
let g:gruvbox_material_foreground = 'mix'

colorscheme gruvbox-material


"
" FZF
"
set rtp+=~/.fzf
nnoremap <C-a> :Files<CR>
nnoremap <C-g> :Rg<CR>
command! -bang -nargs=* Rg call fzf#vim#grep("rg --column --line-number --no-heading --color=always --smart-case ".shellescape(<q-args>), 1, {'options': '--delimiter : --nth 4..'}, <bang>0)

lua require('init')

nnoremap y "+y
vnoremap y "+y
