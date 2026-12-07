vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Disable built-in netrw (replaced by mini.files)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local opt = vim.opt

-- UI & navigation
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.cursorlineopt = "screenline,number"
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.winborder = "single"
opt.pumborder = "single"
opt.fillchars:append({ eob = " ", fold = "╌" })

-- Search
opt.ignorecase = true
opt.smartcase = true

-- Editing & undo
opt.undofile = true
opt.confirm = true
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.breakindent = true

-- Splits
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"

-- Timing
opt.updatetime = 250
opt.timeoutlen = 300

-- Highlight yanked text briefly
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("sixcs_yank_highlight", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})
