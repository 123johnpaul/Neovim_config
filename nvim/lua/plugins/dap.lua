-- DAP supplements. Most adapters are installed by Mason via lang extras.
-- This file exists as a place to add project-level DAP tweaks if needed.
return {
  {
    "mfussenegger/nvim-dap",
    optional = true,
    -- No overrides needed; lang extras configure each language's adapter.
  },
}
