" =============================================================================
" chirolist/vimrc — Vim 9 + Cursor CLI (agent) 連携向け
" =============================================================================
" 前提: Vim 9+ / Cursor CLI の `agent` が PATH にあること
"       (無い場合は g:cursor_agent_cmd でコマンド名を差し替え可能)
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
"
" =============================================================================
" 1. 基本設定
" =============================================================================

" ---- 文字コード --------------------------------------------------------
" ロケール未設定(LANG空)の SSH/非ログインシェルでは encoding が latin1 になり、
" listchars の ▸ で E474 エラーになっていたため明示する
set encoding=utf-8
scriptencoding utf-8
set fileencodings=utf-8,iso-2022-jp,euc-jp,cp932

" ---- プラグイン (vim-plug) ---------------------------------------------
let s:plug_file = expand('~/.vim/autoload/plug.vim')
if empty(glob(s:plug_file))
  silent execute '!curl -fsSLo ' . shellescape(s:plug_file) . ' --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
endif
unlet s:plug_file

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

filetype plugin indent on
syntax on

" ---- カラースキーム ----------------------------------------------------
set background=dark
if &term !~# '^dumb' && &t_Co < 256 && !has('gui_running')
  set t_Co=256
endif
silent! colorscheme molokai

" ---- 画面表示 ----------------------------------------------------------
set nowrap
set number         " 行番号を表示する
set cursorline     " カーソル行の背景色を変える
set cursorcolumn   " カーソル位置のカラムの背景色を変える
set laststatus=2   " ステータス行を常に表示
set cmdheight=2    " メッセージ表示欄を2行確保
set showmatch      " 対応する括弧を強調表示
set helpheight=999 " ヘルプを画面いっぱいに開く
set list           " 不可視文字を表示
set listchars=tab:▸\ 
set ambiwidth=double " □や○文字が崩れる問題を解決
set showmode       " 現在のモードを表示
set showcmd        " 打ったコマンドをステータスラインの下に表示
set ruler          " ステータスラインの右側にカーソルの位置を表示する

" ---- カーソル移動 ------------------------------------------------------
set backspace=indent,eol,start " Backspaceキーの影響範囲に制限を設けない (Vim 9 の既定値)
set whichwrap=b,s,h,l,<,>,[,]  " 行頭行末の左右移動で行をまたぐ
set scrolloff=8                " 上下8行の視界を確保
set sidescrolloff=16           " 左右スクロール時の視界を確保
set sidescroll=1               " 左右スクロールは一文字づつ行う

" ---- ファイル処理 ------------------------------------------------------
set confirm    " 保存されていないファイルがあるときは終了前に保存確認
set hidden     " 保存されていないファイルがあるときでも別のファイルを開くことが出来る
set autoread   " 外部でファイルに変更がされた場合は読みなおす
set nobackup   " ファイル保存時にバックアップファイルを作らない
set noswapfile " ファイル編集中にスワップファイルを作らない
set undofile   " 編集履歴を保存し、閉じた後でも undo できるようにする
if !isdirectory(expand('~/.vim/undo'))
  call mkdir(expand('~/.vim/undo'), 'p', 0700)
endif
set undodir=~/.vim/undo

" ---- 検索/置換 ---------------------------------------------------------
set hlsearch   " 検索文字列をハイライトする
set incsearch  " インクリメンタルサーチを行う
set ignorecase " 大文字と小文字を区別しない
set smartcase  " 大文字と小文字が混在した言葉で検索を行った場合に限り、大文字と小文字を区別する
set wrapscan   " 最後尾まで検索を終えたら次の検索で先頭に移る
set gdefault   " 置換の時 g オプションをデフォルトで有効にする

" ---- タブ/インデント ---------------------------------------------------
set expandtab     " タブ入力を複数の空白入力に置き換える
set tabstop=4     " 画面上でタブ文字が占める幅
set shiftwidth=4  " 自動インデントでずれる幅
set softtabstop=4 " 連続した空白に対してタブキーやバックスペースキーでカーソルが動く幅

" 言語ごとの慣習に合わせたインデント幅 (PHP は 4 のまま)
augroup my_indent
  autocmd!
  autocmd FileType javascript,javascriptreact,typescript,typescriptreact,json,jsonc,yaml,html,css,scss,vue,terraform,terraform-vars,hcl
        \ setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab
  autocmd FileType make setlocal noexpandtab
augroup END

" ---- クリップボード / パス ---------------------------------------------
if has('clipboard')
  set clipboard=unnamed
  if has('unnamedplus')
    set clipboard+=unnamedplus
  endif
endif
set shellslash

" ---- コマンドライン ----------------------------------------------------
set wildmenu wildmode=list:longest,full
set history=10000

" ---- ビープ ------------------------------------------------------------
set visualbell t_vb=
set noerrorbells

" ---- tags / 補完 -------------------------------------------------------
set tags=./tags;,tags
set completeopt=menuone,noselect
set pumheight=15
inoremap <expr><TAB>  pumvisible() ? "\<C-n>" : "\<TAB>"
inoremap <expr><S-TAB> pumvisible() ? "\<C-p>" : "\<S-TAB>"

" ---- 基本キーマップ ----------------------------------------------------
inoremap <silent> jj <ESC>
nnoremap <ESC><ESC> :nohlsearch<CR>

let mapleader = "\<Space>"
nnoremap <silent> <Leader>n :NERDTreeToggle<CR>
nnoremap <silent> <Leader>f :CtrlP<CR>
nnoremap <silent> <Leader>F :CtrlPFunky<CR>
nmap <Leader>c <Plug>(caw:hatpos:toggle)
xmap <Leader>c <Plug>(caw:hatpos:toggle)

" ---- CtrlP -------------------------------------------------------------
let g:ctrlp_match_window = 'order:ttb,min:20,max:20,results:100'
let g:ctrlp_show_hidden = 1
let g:ctrlp_types = ['fil']
let g:ctrlp_extensions = ['funky']
let g:ctrlp_funky_matchtype = 'path'
" plugin/ctrlp.vim が ctrlp_builtins を 2 に戻すため、全プラグイン読込後に再設定
" (これがないと :CtrlPFunky が E684 になる)
augroup my_ctrlp_funky
  autocmd!
  autocmd VimEnter * let g:ctrlp_builtins = len(g:ctrlp_types) - 1
augroup END
let g:ctrlp_working_path_mode = 'ra'
let g:ctrlp_custom_ignore = {
      \ 'dir':  '\v[\/](\.git|node_modules|vendor|\.terraform)$',
      \ }
if executable('rg')
  let g:ctrlp_user_command = 'rg %s --files --hidden --glob "!.git"'
endif

" ---- NERDTree ----------------------------------------------------------
let g:NERDTreeShowHidden = 1

" ---- Terraform ---------------------------------------------------------
let g:terraform_align = 1
let g:terraform_fmt_on_save = 0

" =============================================================================
" 2. Cursor CLI 連携
" =============================================================================
" agent ターミナル・説明レビュー・@参照送信・コミット案・差分確認

if !exists('g:cursor_agent_cmd')
  let g:cursor_agent_cmd = 'agent'
endif

function! s:agent_bin() abort
  if executable(g:cursor_agent_cmd)
    return g:cursor_agent_cmd
  endif
  let l:fallback = expand('~/.local/bin/' . g:cursor_agent_cmd)
  return executable(l:fallback) ? l:fallback : ''
endfunction

" 現在のファイルのプロジェクトルート (git ルート、なければファイルのディレクトリ)
function! s:agent_root() abort
  let l:dir = expand('%:p:h')
  if empty(l:dir) || &buftype !=# ''
    let l:dir = getcwd()
  endif
  if executable('git')
    let l:top = systemlist('git -C ' . shellescape(l:dir) . ' rev-parse --show-toplevel 2>/dev/null')
    if v:shell_error == 0 && !empty(l:top) && isdirectory(l:top[0])
      return l:top[0]
    endif
  endif
  return l:dir
endfunction

" ---- <Space>a : agent ターミナル ---------------------------------------
let s:agent_term_bufnr = -1

function! s:agent_terminal() abort
  " 既に起動中なら再利用
  if s:agent_term_bufnr > 0 && bufexists(s:agent_term_bufnr)
        \ && getbufvar(s:agent_term_bufnr, '&buftype') ==# 'terminal'
        \ && term_getstatus(s:agent_term_bufnr) =~# 'running'
    let l:win = bufwinid(s:agent_term_bufnr)
    if l:win != -1
      call win_gotoid(l:win)
    else
      execute 'botright vertical sbuffer ' . s:agent_term_bufnr
    endif
    return
  endif

  let l:bin = s:agent_bin()
  if empty(l:bin)
    echohl WarningMsg | echomsg 'Cursor CLI (agent) が見つかりません' | echohl None
    return
  endif
  let l:root = s:agent_root()
  let s:agent_term_bufnr = term_start([l:bin], {
        \ 'cwd': l:root,
        \ 'vertical': 1,
        \ 'term_name': 'agent: ' . fnamemodify(l:root, ':t'),
        \ 'exit_cb': function('s:agent_term_exit'),
        \ })
  " 右側に配置
  wincmd L
  setlocal nobuflisted
  " ターミナル内では <Space> をそのまま agent に渡す (ノーマルモードに戻るのは <C-w>N)
  tnoremap <buffer> <Space> <Space>
endfunction

function! s:agent_term_exit(job, status) abort
  " agent が終了したら、編集されたファイルを読み直す
  call timer_start(100, {-> execute('silent! checktime')})
endfunction

nnoremap <silent> <Leader>a :call <SID>agent_terminal()<CR>

" ---- agent 編集の自動再読込 --------------------------------------------
augroup my_autoreload
  autocmd!
  autocmd FocusGained,BufEnter,CursorHold,CursorHoldI * silent! checktime
augroup END

" 分割内のターミナルで作業中 (CursorHold が起きない) でも変更が反映されるよう定期的に確認
function! s:agent_checktime(timer) abort
  if mode() =~# '^[nvt]' && !empty(filter(getbufinfo({'bufloaded': 1}), 'getbufvar(v:val.bufnr, "&buftype") ==# "terminal"'))
    silent! checktime
  endif
endfunction
let s:agent_timer = timer_start(3000, function('s:agent_checktime'), {'repeat': -1})

" ---- <Space>e : agent -p で説明・レビュー (非同期) ---------------------
function! s:agent_visual_text() abort
  let [l:l1, l:c1] = getpos("'<")[1:2]
  let [l:l2, l:c2] = getpos("'>")[1:2]
  let l:lines = getline(l:l1, l:l2)
  if empty(l:lines)
    return ''
  endif
  if visualmode() ==# 'v'
    " 文字単位の選択: 終端文字 (マルチバイト考慮) まで切り出す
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

function! s:agent_scratch(lines) abort
  let l:name = 'CursorAgent'
  let l:cur = win_getid()
  let l:win = bufwinid(bufnr(l:name))
  if bufexists(l:name) && l:win != -1
    call win_gotoid(l:win)
  else
    botright new
    if bufexists(l:name) && bufnr(l:name) != bufnr('%')
      execute 'buffer ' . bufnr(l:name)
    else
      silent! execute 'file ' . l:name
    endif
  endif
  setlocal buftype=nofile bufhidden=hide noswapfile nobuflisted filetype=markdown wrap linebreak
  setlocal modifiable
  silent! %delete _
  call setline(1, a:lines)
  setlocal nomodifiable
  call win_gotoid(l:cur)
endfunction

function! s:agent_explain(text, file, ft, range) abort
  if empty(trim(a:text))
    echohl WarningMsg | echomsg '対象のテキストが空です' | echohl None
    return
  endif
  let l:bin = s:agent_bin()
  call s:agent_scratch(['Cursor Agent: 実行中… (agent -p)', ''])
  if empty(l:bin)
    call s:agent_scratch(['Cursor CLI (agent) が見つかりません。PATH を確認してください。'])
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

  " --mode ask: 読み取り専用 (ファイル編集なし)
  let l:cmd = [l:bin, '-p', '--mode', 'ask', '--output-format', 'text', '--trust', l:prompt]
  let l:state = {'out': [], 'err': []}
  let l:job = job_start(l:cmd, {
        \ 'cwd': s:agent_root(),
        \ 'in_io': 'null',
        \ 'out_cb': {ch, msg -> add(l:state.out, msg)},
        \ 'err_cb': {ch, msg -> add(l:state.err, msg)},
        \ 'exit_cb': function('s:agent_explain_done', [l:state]),
        \ })
  if job_status(l:job) ==# 'fail'
    call s:agent_scratch(['Cursor Agent の起動に失敗しました: ' . l:bin])
  endif
endfunction

function! s:agent_explain_done(state, job, status) abort
  let l:lines = copy(a:state.out)
  if a:status != 0 || empty(filter(copy(l:lines), 'v:val !~# "^\s*$"'))
    let l:lines = ['Cursor Agent がエラーで終了しました (exit ' . a:status . ')', ''] + a:state.err + [''] + l:lines
    if join(a:state.err, ' ') =~? 'login\|auth'
      let l:lines += ['', 'ログインが必要です: ターミナルで agent login を実行してください。']
    endif
  elseif !empty(a:state.err)
    let l:lines += ['', '--- stderr ---'] + a:state.err
  endif
  call s:agent_scratch(l:lines)
endfunction

function! s:agent_explain_visual() abort
  let l:text = s:agent_visual_text()
  let l:range = '選択範囲 (行 ' . line("'<") . '-' . line("'>") . ')'
  call s:agent_explain(l:text, expand('%:p'), &filetype, l:range)
endfunction

function! s:agent_explain_file() abort
  call s:agent_explain(join(getline(1, '$'), "\n"), expand('%:p'), &filetype, 'ファイル全体')
endfunction

xnoremap <silent> <Leader>e :<C-u>call <SID>agent_explain_visual()<CR>
nnoremap <silent> <Leader>e :call <SID>agent_explain_file()<CR>

" ---- <Space>s : @path / @path:L10-20 を agent ターミナルへ --------------
function! s:agent_send_ref(visual) abort
  if empty(expand('%:p')) || (!empty(&buftype) && &buftype !=# 'terminal')
    echohl WarningMsg | echomsg 'ファイルバッファではありません' | echohl None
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

  " agent ターミナルが無ければ開く
  let l:running = s:agent_term_bufnr > 0 && bufexists(s:agent_term_bufnr)
        \ && getbufvar(s:agent_term_bufnr, '&buftype') ==# 'terminal'
        \ && term_getstatus(s:agent_term_bufnr) =~# 'running'
  if !l:running
    call s:agent_terminal()
    let l:running = s:agent_term_bufnr > 0 && bufexists(s:agent_term_bufnr)
          \ && term_getstatus(s:agent_term_bufnr) =~# 'running'
  else
    let l:win = bufwinid(s:agent_term_bufnr)
    if l:win != -1
      call win_gotoid(l:win)
    else
      execute 'botright vertical sbuffer ' . s:agent_term_bufnr
    endif
  endif
  if !l:running
    return
  endif
  call term_sendkeys(s:agent_term_bufnr, substitute(l:ref, '<', '<lt>', 'g'))
  call win_gotoid(bufwinid(s:agent_term_bufnr))
  startinsert
endfunction
nnoremap <silent> <Leader>s :call <SID>agent_send_ref(0)<CR>
xnoremap <silent> <Leader>s :<C-u>call <SID>agent_send_ref(1)<CR>

" ---- <Space>gc : staged diff からコミットメッセージ案 (async) ----------
function! s:agent_commit_msg() abort
  if !executable('git') || system('git rev-parse --is-inside-work-tree 2>/dev/null') !~# 'true'
    echohl WarningMsg | echomsg 'git リポジトリではありません' | echohl None
    return
  endif
  let l:root = trim(system('git rev-parse --show-toplevel'))
  let l:diff = system('git -C ' . shellescape(l:root) . ' diff --staged --no-color')
  if empty(trim(l:diff))
    echohl WarningMsg | echomsg 'ステージされた変更がありません (git add してから実行してください)' | echohl None
    return
  endif
  if len(l:diff) > 60000
    let l:diff = strpart(l:diff, 0, 60000) . "\n... (diff が長いため省略)"
  endif
  let l:bin = s:agent_bin()
  call s:agent_scratch(['Cursor Agent: コミットメッセージを生成中… (agent -p)', ''])
  if empty(l:bin)
    call s:agent_scratch(['Cursor CLI (agent) が見つかりません。PATH を確認してください。'])
    return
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
  let l:cmd = [l:bin, '-p', '--mode', 'ask', '--output-format', 'text', '--trust', l:prompt]
  let l:state = {'out': [], 'err': []}
  let l:job = job_start(l:cmd, {
        \ 'cwd': l:root,
        \ 'in_io': 'null',
        \ 'out_cb': {ch, msg -> add(l:state.out, msg)},
        \ 'err_cb': {ch, msg -> add(l:state.err, msg)},
        \ 'exit_cb': function('s:agent_explain_done', [l:state]),
        \ })
  if job_status(l:job) ==# 'fail'
    call s:agent_scratch(['Cursor Agent の起動に失敗しました: ' . l:bin])
  endif
endfunction
nnoremap <silent> <Leader>gc :call <SID>agent_commit_msg()<CR>

" ---- 支援: ripgrep / gitgutter / <Space>d ------------------------------
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case
  set grepformat=%f:%l:%c:%m
endif

" agent が変更した箇所を sign column で確認
let g:gitgutter_map_keys = 0
let g:gitgutter_grep = executable('rg') ? 'rg' : ''
nmap ]h <Plug>(GitGutterNextHunk)
nmap [h <Plug>(GitGutterPrevHunk)
nmap <Leader>hu <Plug>(GitGutterUndoHunk)
nmap <Leader>hs <Plug>(GitGutterStageHunk)

" <Space>d : 現在のファイルの git diff を下の分割に表示 (git 管理外なら :GitGutterDiffOrig)
function! s:git_diff_file() abort
  if !empty(&buftype)
    echohl WarningMsg | echomsg 'ファイルバッファではありません' | echohl None
    return
  endif
  let l:file = expand('%:p')
  let l:root = ''
  if executable('git') && !empty(l:file)
    let l:top = systemlist('git -C ' . shellescape(expand('%:p:h')) . ' rev-parse --show-toplevel 2>/dev/null')
    if v:shell_error == 0 && !empty(l:top)
      let l:root = l:top[0]
    endif
  endif
  if empty(l:root)
    GitGutterDiffOrig
    return
  endif
  let l:out = systemlist('git -C ' . shellescape(l:root) . ' diff HEAD -- ' . shellescape(l:file) . ' 2>&1')
  if v:shell_error != 0
    " まだコミットの無いリポジトリなど
    let l:out = systemlist('git -C ' . shellescape(l:root) . ' diff -- ' . shellescape(l:file) . ' 2>&1')
  endif
  if empty(l:out)
    echo 'git diff: 変更はありません (' . expand('%:t') . ')'
    return
  endif
  let l:name = 'GitDiff'
  let l:win = bufwinid(bufnr(l:name))
  if bufexists(l:name) && l:win != -1
    call win_gotoid(l:win)
  else
    botright new
    if bufexists(l:name) && bufnr(l:name) != bufnr('%')
      execute 'buffer ' . bufnr(l:name)
    else
      silent! execute 'file ' . l:name
    endif
  endif
  setlocal buftype=nofile bufhidden=hide noswapfile nobuflisted filetype=diff wrap
  setlocal modifiable
  silent! %delete _
  call setline(1, l:out)
  setlocal nomodifiable
  normal! gg
endfunction
nnoremap <silent> <Leader>d :call <SID>git_diff_file()<CR>
