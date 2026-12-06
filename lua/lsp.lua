-- This is where you enable features that only work
-- if there is a language server active in the file

vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP actions',
  callback = function(event)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc })
    end

    map('n', 'K', vim.lsp.buf.hover, 'Hover documentation')
    map('n', '<leader>k', vim.diagnostic.open_float, 'Line diagnostics')
    map('n', 'gd', vim.lsp.buf.definition, 'Go to definition')
    map('n', 'gD', vim.lsp.buf.declaration, 'Go to declaration')
    map('n', 'gi', vim.lsp.buf.implementation, 'Go to implementation')
    map('n', 'go', vim.lsp.buf.type_definition, 'Go to type definition')
    map('n', 'gr', vim.lsp.buf.references, 'Go to references')
    map('n', 'gs', vim.lsp.buf.signature_help, 'Signature help')
    map('n', '<leader>r', vim.lsp.buf.rename, 'Rename symbol')
    map({'n', 'x'}, '<F3>', function() vim.lsp.buf.format({ async = true }) end, 'Format buffer')
    map('n', '<F4>', vim.lsp.buf.code_action, 'Code action')
  end,
})

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
        pathStrict = false, -- makes LazyDev work properly
      },
      workspace = {
        checkThirdParty = false,
        ignoreDir = { ".git", ".github" },
      },
    }
  }
})
vim.lsp.enable('lua_ls')
vim.lsp.enable('pyright')
