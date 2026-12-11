local packages = {
  "ty",
  "ruff",
  "lua-language-server",
  "stylua",
}

return {
  {
    "mason-org/mason.nvim",
    cmd = {
      "Mason",
      "MasonInstall",
      "MasonInstallAll",
      "MasonUninstall",
      "MasonUninstallAll",
      "MasonUpdate",
      "MasonLog",
    },
    opts = {},
    config = function(_, opts)
      require("mason").setup(opts)

      vim.api.nvim_create_user_command("MasonInstallAll", function()
        local registry = require("mason-registry")
        registry.refresh(vim.schedule_wrap(function()
          local targets = vim.list_extend({}, packages)
          if vim.fn.executable("tree-sitter") == 0 then
            table.insert(targets, "tree-sitter-cli")
          end

          local missing = {}
          for _, name in ipairs(targets) do
            local ok, pkg = pcall(registry.get_package, name)
            if not ok then
              vim.notify(("Mason package %q not found"):format(name), vim.log.levels.WARN)
            elseif not pkg:is_installed() and not pkg:is_installing() then
              table.insert(missing, name)
            end
          end

          if #missing == 0 then
            vim.notify("All Mason packages are already installed")
            return
          end

          vim.cmd({ cmd = "MasonInstall", args = missing })
        end))
      end, { desc = "Install all configured Mason packages" })
    end,
  },
}
