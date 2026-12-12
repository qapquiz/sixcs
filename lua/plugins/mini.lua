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
          local path = vim.uv.cwd()
          if buf ~= "" then
            if vim.uv.fs_stat(buf) then
              path = buf
            else
              local dir = vim.fs.dirname(buf)
              if dir and vim.uv.fs_stat(dir) then
                path = dir
              end
            end
          end
          require("mini.files").open(path, true)
        end,
        desc = "File explorer (current file)",
      },
    },
    init = function()
      -- Lazy-load mini.files when opening a directory directly (e.g. `nvim .`)
      vim.api.nvim_create_autocmd("BufEnter", {
        group = vim.api.nvim_create_augroup("sixcs_mini_files_dir", { clear = true }),
        callback = function(ev)
          if package.loaded["mini.files"] then
            return true
          end
          local path = vim.api.nvim_buf_get_name(ev.buf)
          local stat = path ~= "" and vim.uv.fs_stat(path) or nil
          if stat and stat.type == "directory" then
            require("lazy").load({ plugins = { "mini.files" } })
            vim.schedule(function()
              if vim.api.nvim_buf_is_valid(ev.buf) then
                pcall(vim.api.nvim_buf_delete, ev.buf, { force = true })
              end
              require("mini.files").open(path, false)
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
    opts = {},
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
  {
    "nvim-mini/mini.comment",
    version = "*",
    keys = {
      { "<leader>/", mode = { "n", "x" }, desc = "Toggle comment" },
    },
    opts = {
      mappings = {
        comment = "",
        comment_line = "<leader>/",
        comment_visual = "<leader>/",
        textobject = "",
      },
    },
  },
}
