-- LSP overrides. Most configuration is handled by LazyVim lang extras.
-- Only add overrides here when the extras don't cover something.
return {
  -- Use the system rust-analyzer from rustup rather than Mason's copy.
  -- Rustaceanvim is loaded by the lang.rust extra; this just overrides the binary.
  {
    "mrcjkb/rustaceanvim",
    optional = true,
    opts = {
      server = {
        cmd = function()
          -- Prefer the rustup-managed binary; fall back to whatever is on PATH.
          -- ASSUMPTION: rust-analyzer is available via rustup component add rust-analyzer
          local ra = vim.fn.exepath("rust-analyzer")
          return ra ~= "" and { ra } or { "rust-analyzer" }
        end,
      },
    },
  },
}
