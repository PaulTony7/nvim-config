local builtin = require('telescope.builtin')
require('telescope').setup{
  defaults = {
    mappings = {
      i = {
        -- Toggle preview
        ['<C-p>'] = require('telescope.actions.layout').toggle_preview,
        ['<C-d>'] = "delete_buffer"
      }
    },
    preview = {
      hide_on_startup = true
    },
    path_display = {
      "filename_first"
    },
    file_ignore_patterns = {
      ".git"
    },
    vimgrep_arguments = {
      "rg",
      "--color=never",
      "--no-heading",
      "--with-filename",
      "--line-number",
      "--column",
      --"--smart-case", -- Disables ignore case if any are Upper letter
      "--ignore-case"
    }
  }
}

vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
vim.keymap.set('n', '<leader>lf', function()
  builtin.lsp_document_symbols({symbols={"method","function"}, symbol_width=200})
end, { desc = 'Telescope list functions' })
-- List all references
vim.keymap.set('n', '<leader>fr', function()
  builtin.lsp_references()
end, { desc = 'Telescope function references'})

-- Route vim.ui.select through telescope (used by obsidian.nvim pickers/tags/links)
vim.ui.select = function(items, opts, on_choice)
  opts = vim.tbl_extend('force', require('telescope.themes').get_dropdown({ previewer = false }), opts or {})
  return require('telescope._extensions')['ui-select'].select(items, opts, on_choice)
end
