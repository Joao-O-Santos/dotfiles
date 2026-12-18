" SPDX-License-Identifier: CC0-1.0
" Plugin-free configuration. R language-server support is optional.
set number ruler wrapscan scrolloff=1 showmatch clipboard=unnamed
set colorcolumn=72,80
set list listchars=tab:>\ ,trail:-,eol:¬
set termguicolors background=light
set nobackup noswapfile
set autoindent noexpandtab tabstop=8 softtabstop=8 shiftwidth=8 textwidth=79
set formatoptions=tqn21j
set foldmethod=syntax foldlevel=99
set thesaurus=/usr/share/thesaurus/mthesaur.txt
set complete+=s

map <F2> <Esc>:setlocal spell spelllang=pt_pt<CR>
map <F3> <Esc>:setlocal spell spelllang=en_us<CR>
map <F4> <Esc>:setlocal nospell<CR>
map <F6> <Esc>:set background=dark<CR>
map <F7> <Esc>:set background=light<CR>

let g:markdown_fenced_languages = ['r']
" Use our buffer-local mixed-language comment selection instead of the
" runtime Rmd plugin's global CursorMoved handler.
let g:rmd_dynamic_comments = 0
filetype plugin on
filetype indent off
syntax on

" R Markdown and Quarto prose needs HTML comments, but R chunks need #.
function! s:RmdCommentString() abort
  " Recompute only after an edit, not on every cursor movement.
  if get(b:, 'rmd_comment_tick', -1) != b:changedtick
    let l:states = []
    let l:in_r = 0
    let l:fence = ''
    let l:yaml = getline(1) ==# '---'
    let l:line_number = 0
    for l:line in getline(1, '$')
      let l:line_number += 1
      if l:yaml
        if l:line_number > 1 && l:line =~# '^\%(---\|\.\.\.\)\s*$'
          let l:yaml = 0
        endif
      else
        let l:marker = matchstr(l:line, '^ \{0,3}\zs\(`\{3,}\|\~\{3,}\)')
        if !empty(l:marker)
          if empty(l:fence)
            let l:info = strpart(l:line, matchend(l:line, '^ \{0,3}\(`\{3,}\|\~\{3,}\)'))
            " A backtick in the info string invalidates a backtick opener.
            if l:marker[0] !=# '`' || l:info !~# '`'
              let l:fence = l:marker
              let l:in_r = l:info =~? '^\s*{\?r\%([},[:space:]]\|$\)'
            endif
          elseif l:marker[0] ==# l:fence[0] && strlen(l:marker) >= strlen(l:fence)
                \ && l:line =~# '^ \{0,3}[`~]\+\s*$'
            let l:fence = ''
            let l:in_r = 0
          endif
        endif
      endif
      call add(l:states, l:in_r || l:yaml ? '# %s' : '<!-- %s -->')
    endfor
    let b:rmd_comment_states = l:states
    let b:rmd_comment_tick = b:changedtick
  endif
  let &l:commentstring = b:rmd_comment_states[line('.') - 1]
endfunction

augroup personal_filetypes
  autocmd!
  " Hard-wrap typed text, but do not automatically reflow existing paragraphs.
  autocmd FileType * setlocal formatoptions=tqn21j noexpandtab tabstop=8 softtabstop=8 shiftwidth=8
  " Built-in Markdown syntax includes R fences without requiring a parser.
  autocmd FileType markdown lua vim.treesitter.stop(); vim.bo.syntax = 'markdown'
  autocmd FileType c,cpp,mk setlocal nowrap
  autocmd FileType markdown,rmd,quarto,pandoc,gitcommit setlocal textwidth=72 spell spelllang=en_us
  autocmd FileType rmd,quarto call <SID>RmdCommentString()
  autocmd CursorMoved,BufEnter *.Rmd,*.rmd,*.qmd call <SID>RmdCommentString()
  autocmd FileType yaml setlocal expandtab tabstop=4 softtabstop=4 shiftwidth=4 textwidth=79
  autocmd FileType mail setlocal textwidth=0 spell spelllang=pt_pt
  autocmd BufRead,BufNewFile *.csv,*.qsf setlocal textwidth=0 colorcolumn=0
augroup END

lua << EOF
local r_air = vim.fn.exepath('r-air')
if r_air ~= '' and vim.lsp.config and vim.lsp.enable then
  vim.lsp.config('r_air', {
    cmd = { r_air, 'language-server' },
    capabilities = vim.lsp.protocol.make_client_capabilities(),
    filetypes = { 'r' },
    root_markers = { '.git', 'DESCRIPTION', 'renv.lock', '_quarto.yml' },
  })
  vim.lsp.enable('r_air')
end
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(event)
    local opts = { buffer = event.buf, silent = true }
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
  end,
})
EOF
