" encoding / scriptencoding より前は ASCII のみ。
" LANG が空の SSH では初期 encoding が latin1 になり、後続のマルチバイトで
" E474 になる (:help :scriptencoding)。
set encoding=utf-8
scriptencoding utf-8

" =============================================================================
" chirolist/vimrc — Vim 9 + Cursor CLI (agent) 連携向け
" =============================================================================
" 前提: Vim 9+ / Cursor CLI の `agent` が PATH にあること
"       (無い場合は g:cursor_agent_cmd でコマンド名を差し替え可能)
"
" 構成 (:help vimrc / vim-plug):
"   encoding → mapleader → オプション → プラグイン変数
"   → plug#end() → colorscheme → autocmd → マッピング
"   mapleader と、起動時に読まれるプラグイン変数は plug#end() より前。
"   filetype と syntax は plug#end() が有効にする。
"
" Leader = <Space>
"
" Cursor CLI:
"   a           右側の縦分割で agent ターミナルを起動 / 再利用
"   e           説明・レビュー (normal=ファイル全体 / visual=選択範囲)
"   s           現在ファイルの @path 参照を agent に送る (visual なら行範囲付き)
"   gc          staged diff からコミットメッセージ案を生成
"   d           現在ファイルの git diff を下分割に表示
"
" その他:
"   n           NERDTree トグル
"   f / F       CtrlP / CtrlPFunky
"   c           コメントトグル (normal / visual)
"   hs / hu     gitgutter: hunk stage / undo
"   ]h / [h     gitgutter: 次 / 前の hunk
" =============================================================================

" ---- Leader (マッピング定義より前。:help mapleader) --------------------
let mapleader = "\<Space>"

" ---- オプション --------------------------------------------------------
" vimrc があると defaults.vim は読まれない (:help defaults.vim)。
" ここにある設定と重複するものは書かず、足りないものだけ取り込む。
set ttimeout
set ttimeoutlen=100
set display=truncate
set nrformats-=octal

set fileencodings=ucs-bom,utf-8,iso-2022-jp,euc-jp,cp932

set background=dark
if &term !~# '^dumb' && &t_Co < 256 && !has('gui_running')
  set t_Co=256
endif

set nowrap
set number
set cursorline
set cursorcolumn
set laststatus=2
set cmdheight=2
set showmatch
set helpheight=999
set list
" 2文字目の空白はタブの埋め文字。:set だと末尾空白が落ちやすい。
let &listchars = 'tab:▸ '
set ambiwidth=double
" モードは lightline が表示する。cmdline の -- INSERT -- と重ねない。
set noshowmode
set showcmd
set ruler

set backspace=indent,eol,start
set whichwrap=b,s,h,l,<,>,[,]
set scrolloff=8
set sidescrolloff=16
set sidescroll=1

set confirm
set hidden
set autoread
set nobackup
set noswapfile
" undofile を有効にする前に保存先を作る。
if !isdirectory(expand('~/.vim/undo'))
  call mkdir(expand('~/.vim/undo'), 'p', 0700)
endif
set undodir=~/.vim/undo
set undofile

set hlsearch
set incsearch
set ignorecase
set smartcase
set wrapscan
" :s の g フラグが既定で付く。付けるとプラグインの :s も対象になる。
set gdefault
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case
  set grepformat=%f:%l:%c:%m
endif

set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4

if has('clipboard')
  set clipboard=unnamed
  if has('unnamedplus')
    set clipboard+=unnamedplus
  endif
endif
if has('win32')
  set shellslash
endif

set wildmenu
set wildmode=list:longest,full
set history=10000

" ビープも画面フラッシュも出さない (:help 'belloff')
set belloff=all

set tags=./tags;,tags
set completeopt=menuone,noselect
set pumheight=15

" ---- プラグイン変数 (plug#end() より前) --------------------------------
" 起動時に get(g:, ...) で読むもの、および gitgutter のキーマップ生成に使う。
let g:gitgutter_map_keys = 0
let g:NERDTreeShowHidden = 1
let g:terraform_align = 1
let g:terraform_fmt_on_save = 0

let g:ctrlp_match_window = 'order:ttb,min:20,max:20,results:100'
let g:ctrlp_show_hidden = 1
let g:ctrlp_types = ['fil']
let g:ctrlp_extensions = ['funky']
let g:ctrlp_funky_matchtype = 'path'
let g:ctrlp_working_path_mode = 'ra'
let g:ctrlp_custom_ignore = {
      \ 'dir':  '\v[\/](\.git|node_modules|vendor|\.terraform)$',
      \ }
if executable('rg')
  let g:ctrlp_user_command = 'rg %s --files --hidden --glob "!.git"'
endif

let g:cursor_agent_cmd = get(g:, 'cursor_agent_cmd', 'agent')

" ---- vim-plug ----------------------------------------------------------
let s:plug_vim = expand('~/.vim/autoload/plug.vim')
if empty(glob(s:plug_vim))
  silent execute '!curl -fsSLo ' . shellescape(s:plug_vim)
        \ . ' --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  augroup vimrc_plug_install
    autocmd!
    autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
  augroup END
endif
unlet s:plug_vim

call plug#begin('~/.vim/plugged')
Plug 'tomasr/molokai'                 " カラースキーム
Plug 'preservim/nerdtree'             " ファイラ
Plug 'itchyny/lightline.vim'          " ステータスライン
Plug 'ctrlpvim/ctrlp.vim'             " ファイル検索
Plug 'tacahiroy/ctrlp-funky'          " CtrlP: 関数一覧
Plug 'tpope/vim-surround'             " 囲み文字の操作
Plug 'tyru/caw.vim'                   " コメントアウト
Plug 'pangloss/vim-javascript'        " JavaScript
Plug 'hashivim/vim-terraform'         " Terraform (terraform fmt 連携)
Plug 'vim-jp/vimdoc-ja'               " 日本語ヘルプ
Plug 'airblade/vim-gitgutter'         " 変更行の表示 (Cursor agent 編集の確認用)
call plug#end()

" plug#end() が runtimepath を整えたあとで読む。
silent! colorscheme molokai

" ---- autocmd -----------------------------------------------------------
" グループ名を変えたあとの再 source で、古い autocmd が残らないようにする。
for s:old_group in ['my_indent', 'my_ctrlp_funky', 'my_autoreload']
  if exists('#' . s:old_group)
    execute 'augroup ' . s:old_group
    autocmd!
    execute 'augroup END'
    execute 'augroup! ' . s:old_group
  endif
endfor
unlet s:old_group

" 言語ごとのインデント。PHP は全体の 4 のまま。
" パターンに空白が入るとそこでコマンドに分かれるので、連結してから定義する。
augroup vimrc_indent
  autocmd!
  let s:ft_indent2 = [
        \ 'javascript', 'javascriptreact', 'typescript', 'typescriptreact',
        \ 'json', 'jsonc', 'yaml', 'html', 'css', 'scss', 'vue',
        \ 'terraform', 'terraform-vars', 'hcl',
        \ ]
  execute 'autocmd FileType' join(s:ft_indent2, ',')
        \ 'setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab'
  unlet s:ft_indent2
  autocmd FileType make setlocal noexpandtab
augroup END

" plugin/ctrlp.vim が ctrlp_builtins を 2 に戻す。直さないと :CtrlPFunky が E684。
augroup vimrc_ctrlp
  autocmd!
  autocmd VimEnter * let g:ctrlp_builtins = len(g:ctrlp_types) - 1
augroup END
if !has('vim_starting')
  let g:ctrlp_builtins = len(g:ctrlp_types) - 1
endif

" agent が外で書き換えたファイルを読み直す。
augroup vimrc_autoreload
  autocmd!
  autocmd FocusGained,BufEnter,CursorHold,CursorHoldI * silent! checktime
augroup END

" ---- マッピング --------------------------------------------------------
inoremap jj <Esc>
nnoremap <Esc><Esc> <Cmd>nohlsearch<CR>
inoremap <expr> <Tab> pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"

nnoremap <Leader>n <Cmd>NERDTreeToggle<CR>
nnoremap <Leader>f <Cmd>CtrlP<CR>
nnoremap <Leader>F <Cmd>CtrlPFunky<CR>
nmap <Leader>c <Plug>(caw:hatpos:toggle)
xmap <Leader>c <Plug>(caw:hatpos:toggle)

nmap ]h <Plug>(GitGutterNextHunk)
nmap [h <Plug>(GitGutterPrevHunk)
nmap <Leader>hu <Plug>(GitGutterUndoHunk)
nmap <Leader>hs <Plug>(GitGutterStageHunk)

" =============================================================================
" Cursor CLI / git diff
" =============================================================================

function! s:warn(msg) abort
  echohl WarningMsg
  echomsg a:msg
  echohl None
endfunction

function! s:git_toplevel(dir) abort
  if !executable('git') || empty(a:dir)
    return ''
  endif
  let l:top = systemlist('git -C ' . shellescape(a:dir) . ' rev-parse --show-toplevel 2>/dev/null')
  if v:shell_error != 0 || empty(l:top) || !isdirectory(l:top[0])
    return ''
  endif
  return l:top[0]
endfunction

function! s:agent_bin() abort
  if executable(g:cursor_agent_cmd)
    return g:cursor_agent_cmd
  endif
  let l:fallback = expand('~/.local/bin/' . g:cursor_agent_cmd)
  return executable(l:fallback) ? l:fallback : ''
endfunction

" 現在ファイルのプロジェクトルート。git ルートが無ければそのディレクトリ。
function! s:agent_root() abort
  let l:dir = expand('%:p:h')
  if empty(l:dir) || &buftype !=# ''
    let l:dir = getcwd()
  endif
  let l:top = s:git_toplevel(l:dir)
  return empty(l:top) ? l:dir : l:top
endfunction

" name のスクラッチバッファを下分割で開くか再利用する。
" stay が 1 のときはそのウィンドウに留まる。
function! s:open_scratch(name, ftype, lines, stay) abort
  let l:cur = win_getid()
  let l:win = bufwinid(bufnr(a:name))
  if bufexists(a:name) && l:win != -1
    call win_gotoid(l:win)
  else
    botright new
    if bufexists(a:name) && bufnr(a:name) != bufnr('%')
      execute 'buffer ' . bufnr(a:name)
    else
      silent! execute 'file ' . a:name
    endif
  endif
  setlocal buftype=nofile bufhidden=hide noswapfile nobuflisted wrap
  let &l:filetype = a:ftype
  if a:ftype ==# 'markdown'
    setlocal linebreak
  else
    setlocal nolinebreak
  endif
  setlocal modifiable
  silent! %delete _
  call setline(1, a:lines)
  setlocal nomodifiable
  if a:stay
    call cursor(1, 1)
  else
    call win_gotoid(l:cur)
  endif
endfunction

if !exists('s:agent_term_bufnr')
  let s:agent_term_bufnr = -1
endif

function! s:agent_term_alive() abort
  return s:agent_term_bufnr > 0 && bufexists(s:agent_term_bufnr)
        \ && getbufvar(s:agent_term_bufnr, '&buftype') ==# 'terminal'
        \ && term_getstatus(s:agent_term_bufnr) =~# 'running'
endfunction

function! s:agent_term_focus() abort
  let l:win = bufwinid(s:agent_term_bufnr)
  if l:win != -1
    call win_gotoid(l:win)
  else
    execute 'botright vertical sbuffer ' . s:agent_term_bufnr
  endif
endfunction

function! s:agent_terminal() abort
  if s:agent_term_alive()
    call s:agent_term_focus()
    return
  endif

  let l:bin = s:agent_bin()
  if empty(l:bin)
    call s:warn('Cursor CLI (agent) が見つかりません')
    return
  endif
  let l:root = s:agent_root()
  let s:agent_term_bufnr = term_start([l:bin], {
        \ 'cwd': l:root,
        \ 'vertical': 1,
        \ 'term_name': 'agent: ' . fnamemodify(l:root, ':t'),
        \ 'exit_cb': function('s:agent_term_exit'),
        \ })
  if s:agent_term_bufnr <= 0
    call s:warn('Cursor CLI (agent) の起動に失敗しました')
    return
  endif
  wincmd L
  setlocal nobuflisted
  " ターミナルジョブモードでは <Space> を agent に渡す。ノーマルへは <C-w>N。
  tnoremap <buffer> <Space> <Space>
endfunction

function! s:agent_term_exit(job, status) abort
  call timer_start(100, {-> execute('silent! checktime')})
endfunction

nnoremap <Leader>a <Cmd>call <SID>agent_terminal()<CR>

" 分割内のターミナル作業中は CursorHold が来ないので、定期的に確認する。
" 再 source でタイマーが増殖しないよう、既存のものは止める。
if exists('s:agent_timer')
  call timer_stop(s:agent_timer)
  unlet s:agent_timer
endif
if exists('s:agent_checktime_timer')
  call timer_stop(s:agent_checktime_timer)
endif
function! s:agent_checktime(timer) abort
  if mode() =~# '^[nvt]' && !empty(filter(getbufinfo({'bufloaded': 1}), 'getbufvar(v:val.bufnr, "&buftype") ==# "terminal"'))
    silent! checktime
  endif
endfunction
let s:agent_checktime_timer = timer_start(3000, function('s:agent_checktime'), {'repeat': -1})

function! s:agent_visual_text() abort
  let [l:l1, l:c1] = getpos("'<")[1:2]
  let [l:l2, l:c2] = getpos("'>")[1:2]
  let l:lines = getline(l:l1, l:l2)
  if empty(l:lines)
    return ''
  endif
  if visualmode() ==# 'v'
    " 文字単位の選択。終端はマルチバイトを欠けさせない。
    let l:end = l:c2
    if l:end < len(l:lines[-1])
      let l:end += len(matchstr(l:lines[-1][(l:c2 - 1):], '^.')) - 1
    endif
    let l:lines[-1] = strpart(l:lines[-1], 0, l:end)
    let l:lines[0] = strpart(l:lines[0], max([l:c1 - 1, 0]))
  elseif visualmode() ==# "\<C-v>"
    let [l:a, l:b] = [min([l:c1, l:c2]), max([l:c1, l:c2])]
    call map(l:lines, {_, v -> strpart(v, l:a - 1, l:b - l:a + len(matchstr(v[(l:b - 1):], '^.')))})
  endif
  return join(l:lines, "\n")
endfunction

function! s:agent_job_done(state, job, status) abort
  let l:lines = copy(a:state.out)
  if a:status != 0 || empty(filter(copy(l:lines), 'v:val !~# "^\s*$"'))
    let l:lines = ['Cursor Agent がエラーで終了しました (exit ' . a:status . ')', ''] + a:state.err + [''] + l:lines
    if join(a:state.err, ' ') =~? 'login\|auth'
      let l:lines += ['', 'ログインが必要です: ターミナルで agent login を実行してください。']
    endif
  elseif !empty(a:state.err)
    let l:lines += ['', '--- stderr ---'] + a:state.err
  endif
  call s:open_scratch('CursorAgent', 'markdown', l:lines, 0)
endfunction

function! s:agent_run(pending, prompt, cwd) abort
  let l:bin = s:agent_bin()
  call s:open_scratch('CursorAgent', 'markdown', [a:pending, ''], 0)
  if empty(l:bin)
    call s:open_scratch('CursorAgent', 'markdown', ['Cursor CLI (agent) が見つかりません。PATH を確認してください。'], 0)
    return
  endif
  let l:cmd = [l:bin, '-p', '--mode', 'ask', '--output-format', 'text', '--trust', a:prompt]
  let l:state = {'out': [], 'err': []}
  let l:job = job_start(l:cmd, {
        \ 'cwd': a:cwd,
        \ 'in_io': 'null',
        \ 'out_cb': {_, msg -> add(l:state.out, msg)},
        \ 'err_cb': {_, msg -> add(l:state.err, msg)},
        \ 'exit_cb': function('s:agent_job_done', [l:state]),
        \ })
  if job_status(l:job) ==# 'fail'
    call s:open_scratch('CursorAgent', 'markdown', ['Cursor Agent の起動に失敗しました: ' . l:bin], 0)
  endif
endfunction

function! s:agent_explain(text, file, ft, range) abort
  if empty(trim(a:text))
    call s:warn('対象のテキストが空です')
    return
  endif
  let l:fence = repeat('=', 3)
  let l:prompt = join([
        \ '以下のコードを日本語で説明し、問題点・改善点があればレビューしてください。',
        \ 'ファイルの編集やコマンドの実行はせず、説明とレビュー結果のテキストだけを返してください。',
        \ 'ファイル名: ' . (empty(a:file) ? '(無名バッファ)' : a:file),
        \ 'ファイルタイプ: ' . (empty(a:ft) ? '(不明)' : a:ft),
        \ '対象: ' . a:range,
        \ '',
        \ l:fence . a:ft,
        \ a:text,
        \ l:fence,
        \ ], "\n")
  call s:agent_run('Cursor Agent: 実行中… (agent -p)', l:prompt, s:agent_root())
endfunction

function! s:agent_explain_visual() abort
  let l:text = s:agent_visual_text()
  let l:range = '選択範囲 (行 ' . line("'<") . '-' . line("'>") . ')'
  call s:agent_explain(l:text, expand('%:p'), &filetype, l:range)
endfunction

function! s:agent_explain_file() abort
  call s:agent_explain(join(getline(1, '$'), "\n"), expand('%:p'), &filetype, 'ファイル全体')
endfunction

" visual では '< '> が確定してから呼ぶ。 <Cmd> だとマークがまだ動かない。
xnoremap <silent> <Leader>e :<C-u>call <SID>agent_explain_visual()<CR>
nnoremap <Leader>e <Cmd>call <SID>agent_explain_file()<CR>

function! s:agent_send_ref(visual) abort
  if empty(expand('%:p')) || (!empty(&buftype) && &buftype !=# 'terminal')
    call s:warn('ファイルバッファではありません')
    return
  endif
  let l:root = s:agent_root()
  let l:file = expand('%:p')
  let l:rel = (stridx(l:file, l:root . '/') == 0) ? l:file[len(l:root) + 1:] : l:file
  let l:ref = '@' . (l:rel =~# '\s' ? '"' . l:rel . '"' : l:rel)
  if a:visual
    let l:l1 = line("'<")
    let l:l2 = line("'>")
    let l:ref .= (l:l1 == l:l2) ? ':L' . l:l1 : ':L' . l:l1 . '-' . l:l2
  endif
  let l:ref .= ' '

  let l:running = s:agent_term_alive()
  if !l:running
    call s:agent_terminal()
    let l:running = s:agent_term_alive()
  else
    call s:agent_term_focus()
  endif
  if !l:running
    return
  endif
  call term_sendkeys(s:agent_term_bufnr, substitute(l:ref, '<', '<lt>', 'g'))
  call win_gotoid(bufwinid(s:agent_term_bufnr))
  startinsert
endfunction

nnoremap <Leader>s <Cmd>call <SID>agent_send_ref(0)<CR>
xnoremap <silent> <Leader>s :<C-u>call <SID>agent_send_ref(1)<CR>

function! s:agent_commit_msg() abort
  let l:root = s:git_toplevel(getcwd())
  if empty(l:root)
    call s:warn('git リポジトリではありません')
    return
  endif
  let l:diff = system('git -C ' . shellescape(l:root) . ' diff --staged --no-color')
  if empty(trim(l:diff))
    call s:warn('ステージされた変更がありません (git add してから実行してください)')
    return
  endif
  if len(l:diff) > 60000
    let l:diff = strpart(l:diff, 0, 60000) . "\n... (diff が長いため省略)"
  endif
  let l:stat = system('git -C ' . shellescape(l:root) . ' diff --staged --stat --no-color')
  let l:prompt = join([
        \ '以下の git diff --staged の内容から、Conventional Commits 形式のコミットメッセージ案を作成してください。',
        \ '形式: 1行目に type(scope): 要約 (英語, 72文字以内。type は feat/fix/refactor/chore/docs/test/perf/style/ci/build など)。',
        \ '1行空けて、変更内容と理由を日本語の箇条書きで簡潔に書いてください。',
        \ 'コミットメッセージ本文だけを出力し、前置きや説明、コードフェンスは付けないでください。ファイルの編集やコマンド実行はしないでください。',
        \ '',
        \ '--- stat ---',
        \ l:stat,
        \ '--- diff ---',
        \ l:diff,
        \ ], "\n")
  call s:agent_run('Cursor Agent: コミットメッセージを生成中… (agent -p)', l:prompt, l:root)
endfunction

nnoremap <Leader>gc <Cmd>call <SID>agent_commit_msg()<CR>

function! s:git_diff_file() abort
  if !empty(&buftype)
    call s:warn('ファイルバッファではありません')
    return
  endif
  let l:file = expand('%:p')
  let l:root = empty(l:file) ? '' : s:git_toplevel(expand('%:p:h'))
  if empty(l:root)
    GitGutterDiffOrig
    return
  endif
  let l:out = systemlist('git -C ' . shellescape(l:root) . ' diff HEAD -- ' . shellescape(l:file) . ' 2>&1')
  if v:shell_error != 0
    let l:out = systemlist('git -C ' . shellescape(l:root) . ' diff -- ' . shellescape(l:file) . ' 2>&1')
  endif
  if empty(l:out)
    echo 'git diff: 変更はありません (' . expand('%:t') . ')'
    return
  endif
  call s:open_scratch('GitDiff', 'diff', l:out, 1)
endfunction

nnoremap <Leader>d <Cmd>call <SID>git_diff_file()<CR>
