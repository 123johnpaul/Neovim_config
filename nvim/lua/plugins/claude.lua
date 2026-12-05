-- claudecode.nvim — Claude Code inside Neovim.
-- The ai.claudecode LazyVim extra wires up the plugin base.
-- This file overrides the terminal placement and keymaps.
-- ASSUMPTION: command names match coder/claudecode.nvim README as of Dec 2026.
-- If commands differ, run :ClaudeCode<Tab> to discover the actual names.
return {
  {
    "coder/claudecode.nvim",
    opts = {
      -- Use the system claude binary (installed to ~/.local/bin by the official installer)
      -- ASSUMPTION: claude is on PATH; exepath resolves it at runtime
      terminal_cmd = (function()
        local p = vim.fn.exepath("claude")
        return p ~= "" and p or nil
      end)(),
      terminal = {
        provider = "snacks",   -- uses snacks.nvim floating/split terminal
        split_side = "right",
        split_width_percentage = 0.40,
      },
    },
    keys = {
      { "<leader>ac", "<cmd>ClaudeCode<cr>",             desc = "Toggle Claude Code" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>",        desc = "Focus Claude Code" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>",    desc = "Resume Claude session" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>",  desc = "Continue Claude" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>",  desc = "Select Claude model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd<cr>",          desc = "Add buffer to Claude" },
      {
        "<leader>as",
        "<cmd>ClaudeCodeSend<cr>",
        mode = { "n", "v" },
        desc = "Send selection / add file to Claude",
      },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>",   desc = "Accept Claude diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>",     desc = "Deny Claude diff" },
    },
  },
}
