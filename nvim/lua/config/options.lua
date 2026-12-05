-- Options loaded before plugins. Extends LazyVim defaults.
-- See: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- Mouse + clipboard (Wayland: needs wl-clipboard)
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"

-- VS Code feel: absolute line numbers (not relative)
vim.opt.relativenumber = false
vim.opt.number = true

-- Keep context lines when scrolling
vim.opt.scrolloff = 8

-- No colorcolumn guide
vim.opt.colorcolumn = ""
