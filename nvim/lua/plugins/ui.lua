-- UI tweaks: neo-tree sidebar + bufferline tab behaviour
return {
  -- neo-tree: left sidebar at width 32, follow current file, show hidden dimmed
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      window = { width = 32 },
      filesystem = {
        follow_current_file = { enabled = true, leave_dirs_open = false },
        filtered_items = {
          visible = true,         -- show hidden files but dimmed
          hide_dotfiles = false,
          hide_gitignored = false,
        },
      },
    },
  },

  -- bufferline: always show the tab bar even with one file open
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        always_show_bufferline = true,
      },
    },
  },
}
