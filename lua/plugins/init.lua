return {
  -- Colorscheme
  -- Using builtin themes (habamax/unokai) to avoid a heavy plugin.
  -- See lua/config/options.lua for where the colorscheme is set.

  -- LSP & Completion
  { 'neovim/nvim-lspconfig' },
  {
    'hrsh7th/nvim-cmp',
    dependencies = { 'hrsh7th/cmp-nvim-lsp' },
    config = function()
      local cmp = require('cmp')
      cmp.setup({
        sources = {
          {name = 'nvim_lsp'},
        },
        snippet = {
          expand = function(args)
            -- You need Neovim v0.10 to use vim.snippet
            vim.snippet.expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<C-l>'] = cmp.mapping.confirm({ select = true }),
        }),
      })
    end,
  },

  -- Debugging (lazy: loaded on first use via keymaps/commands)
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      'rcarriga/nvim-dap-ui',
      'nvim-neotest/nvim-nio',
    },
    cmd = { 'DapContinue', 'DapToggleBreakpoint', 'DapNew', 'DapEval' },
    keys = {
      { '<leader>du', function() require('dapui').toggle() end, desc = 'Open dap UI' },
      { '<leader>db', function() require('dap').toggle_breakpoint() end, desc = 'Toggle breakpoint' },
      { '<leader>dc', function() require('dap').continue() end, desc = 'Continue execution' },
    },
    config = function()
      require('config.debugging')
    end,
  },

  -- Telescope & Utilities
  {
    'nvim-telescope/telescope.nvim',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-telescope/telescope-ui-select.nvim',
    },
    config = function()
      require('config.telescope')
      require('telescope').load_extension('ui-select')
    end,
  },

  -- File Explorer (Neo-tree)
  {
    'nvim-neo-tree/neo-tree.nvim',
    branch = "v3.x",
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-tree/nvim-web-devicons',
      'MunifTanjim/nui.nvim',
    },
    lazy = false,
    config = function()
      require('config.neotree')
    end,
  },

  -- Specialized
  {
    'sindrets/diffview.nvim',
    config = function()
      require('config.diffview')
    end,
  },
  { 'tikhomirov/vim-glsl' },

  -- Hex editing (:Hexmode toggles a xxd-backed hex view)
  {
    'fidian/hexmode',
    cmd = 'Hexmode',
    config = function()
      vim.g.hexmode_patterns = '*.bin,*.o,*.elf'
      vim.g.hexmode_xxd_options = '-g 1'
    end,
  },

  {
    "folke/lazydev.nvim",
    ft = "lua", -- only load on lua files
    opts = {
      library = {
        -- See the configuration section for more details
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },

  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    config = function ()
      -- nvim-treesitter `main` branch: highlighting/indent are on by default
      -- in Neovim 0.12; parsers are installed imperatively via .install().
      require('nvim-treesitter').install({
        'lua', 'c', 'gdscript', 'godot_resource', 'gdshader',
        'markdown', 'markdown_inline',
      })
    end,
  },
}
