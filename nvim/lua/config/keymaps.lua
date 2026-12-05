-- Keymaps loaded on the VeryLazy event. Adds VS Code-familiar keys on top of LazyVim.
-- LazyVim defaults: https://www.lazyvim.org/keymaps
-- Note: <C-S-f> and <C-S-p> require the terminal to forward Ctrl+Shift combos.
-- kgx (GNOME Console) may not forward these; if a key doesn't work, check
-- the terminal's key-forwarding settings rather than fighting the mapping.

local map = vim.keymap.set

-- Save (LazyVim already has <C-s>; this confirms it and adds insert-mode version)
map({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })

-- Find files (VS Code Ctrl+P)
map("n", "<C-p>", function()
  require("snacks").picker.files()
end, { desc = "Find files" })

-- Grep in project (VS Code Ctrl+Shift+F)
-- ASSUMPTION: terminal forwards <C-S-f>; skip this keymap if it doesn't arrive
map("n", "<C-S-f>", function()
  require("snacks").picker.grep()
end, { desc = "Grep in project" })

-- Toggle file tree (VS Code Ctrl+B)
map("n", "<C-b>", "<cmd>Neotree toggle<cr>", { desc = "Toggle file tree" })

-- Toggle terminal (keep both <C-/> from LazyVim and <C-`> as alias)
map({ "n", "t" }, "<C-`>", function()
  require("snacks").terminal()
end, { desc = "Toggle terminal" })

-- Command palette (VS Code Ctrl+Shift+P)
-- ASSUMPTION: terminal forwards <C-S-p>; skip if it doesn't arrive
map("n", "<C-S-p>", function()
  require("snacks").picker.commands()
end, { desc = "Command palette" })

-- Switch project
map("n", "<leader>fp", function()
  require("snacks").picker.projects()
end, { desc = "Switch project" })
