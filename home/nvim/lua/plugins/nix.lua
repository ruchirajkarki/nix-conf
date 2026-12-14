-- nil (LSP) and alejandra (formatter) come from Nix (home/neovim.nix
-- extraPackages), not Mason: alejandra matches `make fmt` in nix-conf.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nil_ls = { mason = false },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        nix = { "alejandra" },
      },
    },
  },
}
