-- diffview.nvim: VS Code-style side-by-side diff and file history
-- Keys chosen to avoid LazyVim defaults (<leader>gg lazygit, <leader>gb blame, etc.)
return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>",          desc = "Open diff view" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File history (diffview)" },
      { "<leader>gD", "<cmd>DiffviewClose<cr>",         desc = "Close diff view" },
    },
    opts = {},
  },
}
