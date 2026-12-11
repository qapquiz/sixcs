return {
  {
    "ibhagwan/fzf-lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = "FzfLua",
    keys = {
      { "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Find files" },
      { "<leader>fw", "<cmd>FzfLua live_grep<cr>", desc = "Live grep" },
      { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
      { "<leader>fh", "<cmd>FzfLua help_tags<cr>", desc = "Help tags" },
      { "<leader>fr", "<cmd>FzfLua oldfiles<cr>", desc = "Recent files" },
      { "<leader>fd", "<cmd>FzfLua diagnostics_document<cr>", desc = "Document diagnostics" },
      { "<leader>fD", "<cmd>FzfLua diagnostics_workspace<cr>", desc = "Workspace diagnostics" },
      { "<leader>fs", "<cmd>FzfLua lsp_document_symbols<cr>", desc = "Document symbols" },
      { "<leader>fk", "<cmd>FzfLua keymaps<cr>", desc = "Keymaps" },
    },
    init = function()
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.ui.select = function(...)
        require("fzf-lua").register_ui_select()
        return vim.ui.select(...)
      end
    end,
    opts = function()
      local opts = {
        defaults = {
          formatter = "path.filename_first",
        },
        fzf_opts = {
          ["--layout"] = "default",
        },
      }

      if vim.fn.executable("bgrep") == 1 then
        opts.grep = {
          cmd = "bgrep --column --line-number --no-heading --color=always --smart-case --max-columns=4096 -e",
          fn_transform_cmd = function(query, cmd, grep_opts)
            if grep_opts.filename or not query or #query == 0 then
              return
            end
            local me = require("fzf-lua.make_entry")
            local libuv = require("fzf-lua.libuv")
            local search_query, glob_args = me.glob_parse(query, grep_opts)
            if not glob_args then
              return
            end
            local new_cmd = me.rg_insert_args(cmd, glob_args)
            return string.format("%s %s", new_cmd, libuv.shellescape(search_query)), search_query
          end,
        }
      end

      if vim.fn.executable("bfd") == 1 then
        opts.files = {
          cmd = [[bfd --color=never --type f --type l --exclude .git --exclude .jj]],
        }
      end

      return opts
    end,
  },
}
