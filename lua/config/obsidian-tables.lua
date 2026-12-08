-- Markdown table alignment for the Obsidian vault.
-- Rows are re-padded on save (and on <leader>ta); file text stays plain GFM.
local M = require('config.table-align')

vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = vim.fn.expand('~/Notes') .. '/**.md',
  callback = function(ev)
    if not (ev.buf and vim.api.nvim_buf_is_valid(ev.buf)) then return end
    if vim.bo[ev.buf].filetype ~= 'markdown' then return end
    M.align_buffer(ev.buf)
  end,
})

vim.keymap.set('n', '<leader>ta', function()
  if M.align_buffer(0) then
    vim.notify('obsidian: table aligned', vim.log.levels.INFO)
  else
    vim.notify('obsidian: no table to align', vim.log.levels.WARN)
  end
end, { silent = true, desc = 'Align markdown table' })
