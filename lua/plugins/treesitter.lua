return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      local languages = {
        "bash",
        "c",
        "diff",
        "json",
        "lua",
        "luadoc",
        "markdown",
        "markdown_inline",
        "python",
        "query",
        "toml",
        "vim",
        "vimdoc",
        "yaml",
      }

      if #vim.api.nvim_list_uis() > 0 then
        local parser_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "parser")
        local missing = vim.tbl_filter(function(lang)
          return #vim.fn.glob(vim.fs.joinpath(parser_dir, lang .. ".*"), false, true) == 0
        end, languages)

        if #missing > 0 then
          local mason_ts = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin", "tree-sitter")
          if vim.fn.executable("tree-sitter") == 0 and vim.fn.executable(mason_ts) == 1 then
            require("lazy").load({ plugins = { "mason.nvim" } })
          end

          if vim.fn.executable("tree-sitter") == 1 then
            ts.install(missing)
          else
            vim.api.nvim_create_autocmd("User", {
              pattern = "MasonToolsUpdateCompleted",
              once = true,
              callback = function()
                if vim.fn.executable("tree-sitter") == 1 then
                  ts.install(missing)
                end
              end,
            })
          end
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("sixcs_treesitter", { clear = true }),
        callback = function(ev)
          if pcall(vim.treesitter.start, ev.buf) and vim.bo[ev.buf].buftype == "" then
            local lang = vim.treesitter.language.get_lang(ev.match) or ev.match
            local ok, query = pcall(vim.treesitter.query.get, lang, "indents")
            if ok and query then
              vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end
        end,
      })
    end,
  },
}
