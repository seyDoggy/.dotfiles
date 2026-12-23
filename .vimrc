" Portable, zero-plugin Vim configuration

set nocompatible

let mapleader = " "
let maplocalleader = " "

syntax on
filetype plugin indent on

" Editing and search defaults
set hidden
set autoread
set number
set relativenumber
set ignorecase
set smartcase
set incsearch
set hlsearch
set colorcolumn=80
set scrolloff=4

" Truecolor support (guarded for terminal capability)
if has('termguicolors') && ($COLORTERM ==# 'truecolor' || $COLORTERM ==# '24bit')
  if &term =~# '^screen\|^tmux'
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  endif
  set termguicolors
endif

" Default 4-space indentation
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab

if has('autocmd')
  augroup dotfiles_indent
    autocmd!
    autocmd FileType css,scss,html,javascript,typescript,json,yaml,lua
          \ setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab
  augroup END

  augroup dotfiles_restore_cursor
    autocmd!
    autocmd BufReadPost *
          \ if line("'\"") >= 1 && line("'\"") <= line("$") && &ft !~# 'commit' |
          \   execute 'normal! g`"' |
          \ endif
  augroup END
endif

" Keymaps
nnoremap <C-o> o<Esc>
xnoremap p "_dP
nnoremap <leader>r :setlocal wrap linebreak nolist<CR>
nnoremap <leader>R :setlocal nowrap<CR>
