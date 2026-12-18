local root = assert(vim.env.NVIM_TEST_ROOT)
local function check(x, message) if not x then error(message) end end
local function open(name)
  vim.cmd('edit! ' .. root .. name)
end
local function keys(s) vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(s, true, false, true), 'xt', false) end
for _, case in ipairs({{'test.md','markdown',72}, {'test.R','r',79}, {'test.Rmd','rmd',72}, {'test.qmd','quarto',72}, {'test.yaml','yaml',79}}) do
  open(case[1])
  check(vim.bo.filetype == case[2], case[1] .. ' filetype=' .. vim.bo.filetype)
  check(vim.bo.textwidth == case[3], case[1] .. ' textwidth=' .. vim.bo.textwidth)
  check(vim.bo.formatoptions:find('t') and not vim.bo.formatoptions:find('a'), case[1] .. ' formatoptions=' .. vim.bo.formatoptions)
  check(vim.bo.expandtab == (case[2] == 'yaml'), case[1] .. ' expandtab')
  print(case[1], vim.bo.filetype, 'tw=' .. vim.bo.textwidth, 'fo=' .. vim.bo.formatoptions, 'comment=' .. vim.bo.commentstring)
end
for _, name in ipairs({'test.md','test.R','test.Rmd','test.qmd'}) do
  open(name)
  vim.api.nvim_buf_set_lines(0,0,-1,false,{''})
  keys('i' .. string.rep('word ', 25) .. '<Esc>')
  check(vim.api.nvim_buf_line_count(0) > 1, name .. ' did not hard wrap during insertion')
  vim.api.nvim_buf_set_lines(0,0,-1,false,{'short existing line', 'next existing line'})
  keys('ggA extra<Esc>')
  check(vim.api.nvim_buf_line_count(0) == 2 and vim.api.nvim_buf_get_lines(0,1,2,false)[1] == 'next existing line', name .. ' unexpectedly reflowed')
  vim.api.nvim_buf_set_lines(0,0,-1,false,{string.rep('word ',25)})
  keys('gggqq')
  check(vim.api.nvim_buf_line_count(0) > 1, name .. ' gq did not reflow')
end
for _, case in ipairs({{'test.md','```r'}, {'test.Rmd','```{r}'}, {'test.qmd','```{r}'}}) do
  open(case[1]); vim.api.nvim_buf_set_lines(0,0,-1,false,{'# Heading', '', case[2], 'x <- function(y) TRUE', '```'})
  vim.cmd('syntax sync fromstart')
  print('syntax diagnostics', vim.bo.syntax, vim.inspect(vim.b.current_syntax), vim.inspect(vim.b.ts_highlight))
  local heading=vim.fn.synIDattr(vim.fn.synID(1,3,1),'name')
  local group=vim.fn.synIDattr(vim.fn.synID(4,6,1),'name')
  print(case[1], 'heading='..heading, 'R function='..group)
  check(heading ~= '', case[1] .. ' missing heading highlight')
  check(group:match('^r'), case[1] .. ' missing R syntax: '..group)
end
open('test.R'); vim.api.nvim_buf_set_lines(0,0,-1,false,{'x <- function(y) TRUE'}); vim.cmd('syntax sync fromstart'); vim.cmd('redraw!')
print('R syntax diagnostics', vim.bo.syntax, vim.inspect(vim.b.current_syntax), vim.inspect(vim.b.ts_highlight), vim.fn.synIDattr(vim.fn.synID(1,6,1),'name'))
check(vim.fn.synIDattr(vim.fn.synID(1,6,1),'name'):match('^r'), 'R syntax')
for _, case in ipairs({{'test.R','#'}, {'test.md','<!--'}}) do
  open(case[1]); vim.api.nvim_buf_set_lines(0,0,-1,false,{'some text'}); keys('gggcc')
  local line=vim.api.nvim_get_current_line(); print(case[1], 'native comment='..line)
  check(line:find(case[2],1,true), case[1] .. ' native comment failed')
  keys('gcc'); check(vim.api.nvim_get_current_line() == 'some text', case[1] .. ' uncomment failed')
end
for _, name in ipairs({'test.Rmd', 'test.qmd'}) do
  open(name)
  vim.api.nvim_buf_set_lines(0,0,-1,false,{'---', 'title: test', '---', 'Prose here', '```{r}', 'x <- 1', '```', 'More prose'})
  for _, case in ipairs({{2, '#'}, {4, '<!--'}, {6, '#'}, {8, '<!--'}}) do
    vim.api.nvim_win_set_cursor(0, {case[1], 0})
    vim.cmd('doautocmd CursorMoved')
    local original = vim.api.nvim_get_current_line()
    keys('gcc')
    check(vim.api.nvim_get_current_line():find(case[2], 1, true), name .. ' wrong comment at line ' .. case[1])
    keys('gcc')
    check(vim.api.nvim_get_current_line() == original, name .. ' failed uncomment at line ' .. case[1])
  end
end
-- Distinguish nested-looking markers from genuine matching closers, and
-- ensure edits invalidate the cached states even without changing buffers.
for _, name in ipairs({'test.Rmd', 'test.qmd'}) do
  open(name)
  local lines = {
    '---', 'example: "```{r}"', '---', 'prose',
    '````{r}', 'x <- 1', '```', 'still_r <- TRUE', '~~~', 'still_r <- TRUE',
    '````', 'prose', '~~~{r}', 'x <- 1', '~~', 'still_r <- TRUE',
    '~~~', 'prose', '```{python}', 'not R', '```', 'prose',
    '```{r, echo=TRUE}', 'x <- 1', '``` trailing text', 'still_r <- TRUE', '```', 'prose',
  }
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  for _, case in ipairs({{2, '# %s'}, {4, '<!-- %s -->'}, {6, '# %s'}, {8, '# %s'},
    {10, '# %s'}, {12, '<!-- %s -->'}, {14, '# %s'}, {16, '# %s'},
    {18, '<!-- %s -->'}, {20, '<!-- %s -->'}, {24, '# %s'}, {26, '# %s'}, {28, '<!-- %s -->'}}) do
    vim.api.nvim_win_set_cursor(0, {case[1], 0})
    vim.cmd('doautocmd CursorMoved')
    check(vim.bo.commentstring == case[2], name .. ' wrong fence comment at line ' .. case[1] .. ': ' .. vim.bo.commentstring)
  end
  vim.api.nvim_buf_set_lines(0, 4, 5, false, {'````{python}'})
  vim.api.nvim_win_set_cursor(0, {8, 0})
  vim.cmd('doautocmd CursorMoved')
  check(vim.bo.commentstring == '<!-- %s -->', name .. ' did not invalidate fence cache after edit')
end
if vim.fn.exepath('r-air') ~= '' then
  open('test.R')
  local attached=vim.wait(10000, function() return #vim.lsp.get_clients({bufnr=0, name='r_air'}) > 0 end, 100)
  check(attached, 'r-air did not attach')
  print('r-air attached:', vim.lsp.get_clients({bufnr=0,name='r_air'})[1].config.cmd[1])
else print('SKIP r-air executable missing') end
print('PASS')
vim.cmd('qa!')
