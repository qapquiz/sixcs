return {
  {
    "nvim-mini/mini.files",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      {
        "<leader>ee",
        function()
          require("mini.files").open(vim.uv.cwd(), true)
        end,
        desc = "File explorer (cwd)",
      },
      {
        "<leader>ef",
        function()
          local buf = vim.api.nvim_buf_get_name(0)
          require("mini.files").open(buf ~= "" and buf or vim.uv.cwd(), true)
        end,
        desc = "File explorer (current file)",
      },
    },
    init = function()
      -- Lazy-load mini.files when opening a directory directly (e.g. `nvim .`)
      vim.api.nvim_create_autocmd("BufEnter", {
        group = vim.api.nvim_create_augroup("sixcs_mini_files_dir", { clear = true }),
        callback = function()
          if package.loaded["mini.files"] then
            return true
          end
          local path = vim.api.nvim_buf_get_name(0)
          local stat = path ~= "" and vim.uv.fs_stat(path) or nil
          if stat and stat.type == "directory" then
            require("lazy").load({ plugins = { "mini.files" } })
            vim.schedule(function()
              if vim.api.nvim_buf_is_valid(0) then
                require("mini.files").open(path, false)
              end
            end)
            return true
          end
        end,
      })
    end,
    opts = {
      windows = {
        preview = true,
        width_focus = 30,
        width_preview = 30,
      },
      options = {
        use_as_default_explorer = true,
      },
    },
  },
  {
    "nvim-mini/mini.statusline",
    version = "*",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      use_icons = true,
    },
  },
  {
    "nvim-mini/mini.tabline",
    version = "*",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      show_icons = true,
    },
  },
  {
    "nvim-mini/mini.bufremove",
    version = "*",
    keys = {
      {
        "<leader>x",
        function()
          require("mini.bufremove").delete(0, false)
        end,
        desc = "Close buffer",
      },
    },
  },
}
