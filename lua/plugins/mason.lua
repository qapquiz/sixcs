local mason_bin = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin")

local function has_tool(name)
  return vim.fn.executable(name) == 1
    or vim.fn.executable(vim.fs.joinpath(mason_bin, name)) == 1
end

local tools = {
  { pkg = "stylua", bin = "stylua" },
}
if vim.fn.executable("tree-sitter") == 0 then
  table.insert(tools, { pkg = "tree-sitter-cli", bin = "tree-sitter" })
end

local ensure_installed = {}
local needs_install = false
for _, tool in ipairs(tools) do
  table.insert(ensure_installed, tool.pkg)
  if not has_tool(tool.bin) then
    needs_install = true
  end
end

return {
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    opts = {},
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    cmd = { "MasonToolsInstall", "MasonToolsUpdate", "MasonToolsClean" },
    event = needs_install and "VeryLazy" or nil,
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = ensure_installed,
      run_on_start = false,
    },
    config = function(_, opts)
      local mti = require("mason-tool-installer")
      mti.setup(opts)
      if needs_install then
        mti.run_on_start()
      end
    end,
  },
}
