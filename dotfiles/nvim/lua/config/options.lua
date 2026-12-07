-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Localleader en | porque el teclado latinoamericano no tiene tecla \
vim.g.maplocalleader = "|"

-- basedpyright (fork de pyright, mejor inferencia de tipos) en vez del default
vim.g.lazyvim_python_lsp = "basedpyright"
