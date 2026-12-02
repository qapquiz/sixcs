return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = vim.fn.executable("tree-sitter") == 1 and {} or { "tree-sitter-cli" },
    },
  },
}
