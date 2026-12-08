return {
  {
    'obsidian-nvim/obsidian.nvim',
    version = '*',
    lazy = true,
    ft = 'markdown',
    cmd = { 'Obsidian' },
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = function()
      return require('config.obsidian')
    end,
    config = function(_, opts)
      require('obsidian').setup(opts)
    end,
  },
}
