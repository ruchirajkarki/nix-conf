-- Options are automatically loaded before lazy.nvim startup
-- Default options: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- Kept from the previous kickstart config.
vim.opt.scrolloff = 10
vim.opt.confirm = true

-- Over SSH (the VPS hosts) there is no system clipboard; LazyVim already
-- skips "unnamedplus" there, and Neovim falls back to OSC 52.
