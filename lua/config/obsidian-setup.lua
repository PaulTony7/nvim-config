-- Obsidian vault: ~/Notes (see ~/Notes/.obsidian)
-- Loaded at startup from `config` section of config.lua, BEFORE obsidian.nvim
-- checks conceallevel on the first vault buffer.
local vault = vim.fn.expand('~/Notes')

-- Render [[links]], #tags and checkboxes (conceal) in the vault only
vim.api.nvim_create_autocmd('BufEnter', {
  pattern = vault .. '/**.md',
  callback = function()
    vim.opt_local.conceallevel = 2
    vim.opt_local.concealcursor = 'nc'
    vim.opt_local.spell = false
    vim.opt_local.wrap = true
  end,
})

-- Keymaps (leader is <Space>); :Obsidian commands lazy-load obsidian.nvim on use
local map = function(lhs, rhs, desc)
  vim.keymap.set('n', lhs, rhs, { silent = true, desc = desc })
end

map('<leader>on', '<cmd>Obsidian quick_switch<cr>', 'Obsidian: switch note')
map('<leader>oq', '<cmd>Obsidian new<cr>', 'Obsidian: new note')
map('<leader>oc', '<cmd>Obsidian today<cr>', 'Obsidian: today')
map('<leader>oy', '<cmd>Obsidian yesterday<cr>', 'Obsidian: yesterday')
map('<leader>ol', '<cmd>Obsidian links<cr>', 'Obsidian: links in note')
map('<leader>ob', '<cmd>Obsidian backlinks<cr>', 'Obsidian: backlinks')
map('<leader>ot', '<cmd>Obsidian tags<cr>', 'Obsidian: tags')
map('<leader>os', '<cmd>Obsidian search<cr>', 'Obsidian: search vault')
map('<leader>o.', '<cmd>Obsidian follow_link<cr>', 'Obsidian: follow link under cursor')

-- Markdown table alignment (BufWritePre + <leader>ta)
require('config.obsidian-tables')
