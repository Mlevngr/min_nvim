" Minimal portable Neovim configuration generated from the current Lua setup.
" Target: Neovim 0.4.3.  Keep this file Vimscript-only for compatibility.

if !has('nvim')
  echoerr 'This configuration is for Neovim.'
  finish
endif

if !has('nvim-0.4.3')
  echohl WarningMsg
  echom 'min_nvim: target runtime is Neovim 0.4.3 or newer; some features may not work here.'
  echohl None
endif

let s:config_dir = fnamemodify(resolve(expand('<sfile>:p')), ':h')
execute 'set runtimepath^=' . fnameescape(s:config_dir)
execute 'set runtimepath+=' . fnameescape(s:config_dir . '/after')

let mapleader = ' '
let maplocalleader = ' '
let g:mapleader = ' '
let g:maplocalleader = ' '
let g:have_nerd_font = get(g:, 'have_nerd_font', 1)

" Data lives next to this config, so the directory can be copied anywhere.
let s:data_dir = get(g:, 'min_nvim_data_dir', s:config_dir . '/.data')
let s:plugged_dir = get(g:, 'min_nvim_plugged_dir', s:config_dir . '/plugged')
call mkdir(s:data_dir . '/swap', 'p')
call mkdir(s:data_dir . '/undo', 'p')
call mkdir(s:data_dir . '/backup', 'p')

" ---------------------------------------------------------------------------
" Options migrated from the current config, rewritten for Neovim 0.4.3.
" ---------------------------------------------------------------------------
set number
set mouse=a
set noshowmode
set termguicolors
set clipboard=
set virtualedit=onemore
set breakindent
set ignorecase
set smartcase
set signcolumn=yes
set updatetime=250
set timeoutlen=300
set splitright
set splitbelow
set list
set listchars=tab:\|\ ,trail:·,nbsp:␣
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set inccommand=split
set cursorline
set scrolloff=10
set wildmenu
set wildmode=longest:full,full
set hidden
set shortmess+=c
set completeopt=menuone,noinsert,noselect

if has('persistent_undo')
  set undofile
  execute 'set undodir=' . fnameescape(s:data_dir . '/undo//')
endif
execute 'set directory=' . fnameescape(s:data_dir . '/swap//')
execute 'set backupdir=' . fnameescape(s:data_dir . '/backup//')
set writebackup

if exists('$KITTY_WINDOW_ID') && $KITTY_WINDOW_ID !=# ''
  set title
  set titlestring=\ %t
endif

filetype plugin indent on
syntax enable

" ---------------------------------------------------------------------------
" Plugin bootstrap.  Run ./install.sh once to install vim-plug + plugins.
" If vim-plug is absent, the core config still works.
" ---------------------------------------------------------------------------
let s:plug_vim = s:config_dir . '/autoload/plug.vim'
if filereadable(s:plug_vim)
  call plug#begin(s:plugged_dir)

  " Compatibility replacements for the current lazy.nvim/Lua plugin set.
  Plug 'sheerun/vim-polyglot', { 'tag': 'v4.17.1' }
  Plug 'lervag/vimtex', { 'tag': 'v2.15' }
  Plug 'preservim/nerdtree', { 'tag': '6.10.16' }
  Plug 'itchyny/lightline.vim'
  Plug 'airblade/vim-gitgutter'
  Plug 'tpope/vim-commentary'
  Plug 'tpope/vim-surround'
  Plug 'tpope/vim-repeat'
  Plug 'jiangmiao/auto-pairs'
  Plug 'junegunn/fzf'
  Plug 'junegunn/fzf.vim'

  " Vimscript colorscheme equivalents for the current theme set.
  Plug 'ghifarit53/tokyonight-vim'
  Plug 'catppuccin/vim', { 'as': 'catppuccin' }
  Plug 'morhetz/gruvbox'
  Plug 'joshdick/onedark.vim'
  Plug 'sainnhe/everforest', { 'tag': 'v0.2.3' }

  call plug#end()
else
  echohl WarningMsg
  echom 'min_nvim: vim-plug is not installed. Run ./install.sh from this directory.'
  echohl None
endif

" ---------------------------------------------------------------------------
" Theme selector: :Theme [name].  Default can be overridden with NVIM_THEME.
" Try: tokyonight, everforest, gruvbox, onedark, catppuccin_mocha.
" ---------------------------------------------------------------------------
let g:everforest_background = get(g:, 'everforest_background', 'hard')
let g:everforest_transparent_background = get(g:, 'everforest_transparent_background', 1)
let g:tokyonight_style = get(g:, 'tokyonight_style', 'storm')
let g:tokyonight_transparent_background = get(g:, 'tokyonight_transparent_background', 1)
let g:lightline = get(g:, 'lightline', {
      \ 'colorscheme': 'onedark',
      \ 'active': {
      \   'left': [ [ 'mode', 'paste' ], [ 'readonly', 'filename', 'modified' ] ],
      \   'right': [ [ 'lineinfo' ], [ 'percent' ], [ 'fileformat', 'fileencoding', 'filetype' ] ]
      \ },
      \ 'component_function': { 'lineinfo': 'MinNvimLineInfo' }
      \ })

function! MinNvimLineInfo() abort
  return printf('%d/%d:%d/%d', line('.'), line('$'), virtcol('.'), strdisplaywidth(getline('.')))
endfunction

function! s:TransparentHighlights() abort
  highlight Normal guibg=NONE ctermbg=NONE
  highlight NonText guibg=NONE ctermbg=NONE
  highlight SignColumn guibg=NONE ctermbg=NONE
  highlight LineNr guibg=NONE ctermbg=NONE
  highlight CursorLineNr gui=bold cterm=bold
  silent! highlight WinSeparator guifg=#3b3f51
  silent! highlight VertSplit guifg=#3b3f51 guibg=NONE ctermbg=NONE
endfunction

function! s:SetTheme(...) abort
  let l:scheme = a:0 && a:1 !=# '' ? a:1 : get(g:, 'colors_name', '')
  if l:scheme ==# ''
    let l:scheme = exists('$NVIM_THEME') && $NVIM_THEME !=# '' ? $NVIM_THEME : 'tokyonight'
  endif
  try
    execute 'colorscheme ' . l:scheme
    call s:TransparentHighlights()
    let g:colorscheme = l:scheme
  catch /^Vim\%((\a\+)\)\=:E185/
    if !get(g:, 'min_nvim_quiet_theme_warning', 0)
      echohl WarningMsg
      echom 'min_nvim: colorscheme not found: ' . l:scheme
      echohl None
    endif
  endtry
endfunction

command! -nargs=? -complete=color Theme call <SID>SetTheme(<q-args>)
augroup MinNvimTheme
  autocmd!
  autocmd ColorScheme * call <SID>TransparentHighlights()
augroup END
call s:SetTheme(exists('$NVIM_THEME') && $NVIM_THEME !=# '' ? $NVIM_THEME : 'tokyonight')

" ---------------------------------------------------------------------------
" VimTeX settings migrated from the current config.
" ---------------------------------------------------------------------------
let g:vimtex_syntax_enabled = 0
let g:tex_flavor = 'latex'
let g:vimtex_view_method = 'zathura_simple'
let g:vimtex_view_zathura_options = '-c ' . s:config_dir . '/zathura'
let g:vimtex_view_automatic = 0
let g:vimtex_view_forward_search_on_start = 0
let g:vimtex_view_zathura_use_synctex = 1
let g:vimtex_callback_progpath = exepath('nvim')
let g:vimtex_quickfix_mode = 0
let g:vimtex_compiler_method = 'latexmk'
let g:vimtex_compiler_latexmk = {
      \ 'continuous': 1,
      \ 'options': [
      \   '-cd',
      \   '-lualatex',
      \   '-synctex=1',
      \   '-interaction=nonstopmode',
      \   '-file-line-error',
      \   '-shell-escape',
      \ ],
      \ }
let g:vimtex_compiler_latexmk_engines = { '_': '-lualatex' }
let g:min_nvim_vimtex_auto_compile = get(g:, 'min_nvim_vimtex_auto_compile', 1)

" Polyglot compatibility workaround from the current config.
let g:polyglot_disabled = get(g:, 'polyglot_disabled', []) + ['autoindent', 'ftdetect']

" Prefer xclip clipboard when available; otherwise provide OSC52 yank mappings.
if executable('xclip') && exists('$DISPLAY') && $DISPLAY !=# ''
  let g:clipboard = {
        \ 'name': 'xclip',
        \ 'copy': { '+': 'xclip -selection clipboard', '*': 'xclip -selection primary' },
        \ 'paste': { '+': 'xclip -selection clipboard -o', '*': 'xclip -selection primary -o' },
        \ 'cache_enabled': 0,
        \ }
endif

function! s:VisualSelection() abort
  let [l:line_start, l:column_start] = getpos("'<")[1:2]
  let [l:line_end, l:column_end] = getpos("'>")[1:2]
  let l:lines = getline(l:line_start, l:line_end)
  if empty(l:lines)
    return ''
  endif
  let l:lines[-1] = l:lines[-1][: l:column_end - 1]
  let l:lines[0] = l:lines[0][l:column_start - 1:]
  return join(l:lines, "\n")
endfunction

function! s:Osc52Copy(text) abort
  if a:text ==# '' || !executable('base64')
    return
  endif
  let l:b64 = system('base64 | tr -d "\n"', a:text)
  if v:shell_error == 0 && filereadable('/dev/tty')
    call system('printf "\033]52;c;' . l:b64 . '\007" > /dev/tty')
  endif
endfunction

" ---------------------------------------------------------------------------
" Keymaps migrated/adapted from the current config.
" ---------------------------------------------------------------------------
nnoremap j gj
nnoremap k gk
nnoremap <silent> <Esc> :nohlsearch<CR>
nnoremap <silent> <leader>q :copen<CR>
nnoremap <silent> <leader>tt :split<CR>:resize 12<CR>:terminal<CR>:startinsert<CR>
nnoremap <silent> <leader>tv :vsplit<CR>:terminal<CR>:startinsert<CR>
tnoremap <Esc><Esc> <C-\><C-n>
nnoremap <C-h> <C-w><C-h>
nnoremap <C-l> <C-w><C-l>
nnoremap <C-j> <C-w><C-j>
nnoremap <C-k> <C-w><C-k>
nnoremap <silent> <Tab> :bnext<CR>
nnoremap <silent> <S-Tab> :bprevious<CR>
nnoremap <silent> <leader>bd :bdelete<CR>
nnoremap <silent> <leader>e :NERDTreeToggle<CR>
nnoremap <silent> <leader>sf :Files<CR>
nnoremap <silent> <leader>sg :Rg<CR>
nnoremap <silent> <leader>sh :Helptags<CR>
nnoremap <silent> <leader>sb :Buffers<CR>
nnoremap <silent> <leader>u :AutoPairsToggle<CR>
nnoremap <silent> <leader>yy :call <SID>Osc52Copy(getline('.'))<CR>
xnoremap <silent> <leader>y :<C-u>call <SID>Osc52Copy(<SID>VisualSelection())<CR>

" ---------------------------------------------------------------------------
" Autocommands migrated/adapted from the current config.
" ---------------------------------------------------------------------------
augroup MinNvimCore
  autocmd!
  autocmd FileType verilog,systemverilog setlocal commentstring=//\ %s
  autocmd FileType verilog,systemverilog setlocal indentkeys-==endmodule
  autocmd BufRead,BufNewFile *.kdl,*.KDL setfiletype kdl
augroup END

augroup MinNvimTex
  autocmd!
  autocmd FileType tex,plaintex nnoremap <buffer> <silent> <leader>ll :VimtexCompile<CR>
  autocmd FileType tex,plaintex nnoremap <buffer> <silent> <leader>lv :VimtexView<CR>
  autocmd FileType tex,plaintex nnoremap <buffer> <silent> <leader>lk :VimtexStop<CR>
  autocmd FileType tex,plaintex nnoremap <buffer> <C-LeftMouse> <LeftMouse><C-w>gf
  autocmd FileType tex,plaintex if g:min_nvim_vimtex_auto_compile | silent! VimtexCompile | endif
augroup END
