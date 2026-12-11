let g:coc_global_extensions = [
  \ 'coc-explorer',
  \ 'coc-pyright',
  \ 'coc-snippets',
  \ ]

" Tab: 候補表示中なら選択中の候補で確定、それ以外は通常のTab
inoremap <silent><expr> <Tab>  coc#pum#visible() ? coc#pum#confirm() : "\<Tab>"
" Enter: 候補表示中なら確定、それ以外は通常の改行
inoremap <silent><expr> <CR>   coc#pum#visible() ? coc#pum#confirm() : "\<CR>"
" 上下矢印: 候補を移動（テキストは挿入せず選択だけ）
inoremap <silent><expr> <Down> coc#pum#visible() ? coc#pum#next(0) : "\<Down>"
inoremap <silent><expr> <Up>   coc#pum#visible() ? coc#pum#prev(0) : "\<Up>"

" coc-explorer
nnoremap <C-q> <Cmd>CocCommand explorer<CR>

" coc-explorer だけが残ったら閉じる
augroup coc_explorer_autoquit
  autocmd!
  autocmd BufEnter * if winnr('$') == 1 && &filetype ==# 'coc-explorer' | quit | endif
augroup END
