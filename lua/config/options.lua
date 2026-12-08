vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.keymap.set('n', '<Space>', '<Nop>', { silent = true, remap = false })

-- Indents
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.autoindent = true

vim.opt.clipboard = 'unnamedplus'

vim.wo.number = true
vim.wo.relativenumber = true
vim.o.scrolloff = 8

vim.o.wrap = false

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.cursorline = true

--Theme options
vim.opt.termguicolors = true
vim.opt.background = 'dark'
vim.opt.signcolumn = 'yes'
pcall(vim.cmd.colorscheme, 'habamax')

--Status Line
vim.o.statusline = '%f%m%r %=%14.(%l,%c%V%)'

-- disable shada files
vim.opt.shadafile = 'NONE'
