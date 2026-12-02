return {
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    opts = {},
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    cmd = { "MasonToolsInstall", "MasonToolsUpdate", "MasonToolsClean" },
    event = vim.fn.executable("tree-sitter") == 0 and "VeryLazy" or nil,
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = vim.fn.executable("tree-sitter") == 1 and {} or { "tree-sitter-cli" },
    },
    config = function(_, opts)
      local mti = require("mason-tool-installer")
      mti.setup(opts)
      if #opts.ensure_installed > 0 then
        mti.run_on_start()
      end
    end,
  },
}
