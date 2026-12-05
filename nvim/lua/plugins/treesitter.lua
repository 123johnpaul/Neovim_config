-- Ensure all required language parsers are auto-installed on first sync.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "bash", "c", "cmake", "cpp", "c_sharp", "css", "dockerfile",
        "go", "html", "java", "javascript", "json", "lua", "luadoc",
        "markdown", "markdown_inline", "php", "python", "query",
        "regex", "rust", "sql", "toml", "tsx", "typescript",
        "vim", "vimdoc", "yaml",
      },
    },
  },
}
