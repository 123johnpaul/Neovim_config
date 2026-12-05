-- Ensure debug adapters and tools that lang extras may not cover are installed.
-- LazyVim lang extras install most LSP servers; this fills remaining gaps.
return {
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        -- Debug adapters
        "codelldb",           -- Rust + C/C++
        "js-debug-adapter",   -- TypeScript / JavaScript
        "java-debug-adapter", -- Java
        "java-test",          -- Java test runner
        "debugpy",            -- Python
        "php-debug-adapter",  -- PHP
        "netcoredbg",         -- C#

        -- Formatters / linters not always pulled in by lang extras
        "ruff",               -- Python formatter+linter
        "gofumpt",            -- Go formatter
        "goimports",          -- Go import organiser
        "golangci-lint",      -- Go multi-linter
        "php-cs-fixer",       -- PHP formatter
        "csharpier",          -- C# formatter
      },
    },
  },
}
