local map = vim.keymap.set

-- Move between windows using Ctrl+hjkl
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Switch buffers using Tab / Shift+Tab
map("n", "<Tab>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })

-- Send text to system clipboard asynchronously via clip.exe on WSL, or `+` register elsewhere
local function write_clipboard(text, reg_value, reg_type, notify_text)
  vim.fn.setreg('"', reg_value or text, reg_type)

  local clip = vim.fn.exepath("clip.exe")
  if clip ~= "" then
    vim.system({ clip }, { stdin = text }, function(result)
      if result.code ~= 0 then
        vim.schedule(function()
          vim.notify("Copy to Windows clipboard failed", vim.log.levels.ERROR)
        end)
      end
    end)
  elseif vim.fn.has("clipboard") == 1 then
    vim.fn.setreg("+", reg_value or text, reg_type)
  end

  if notify_text then
    vim.notify(text)
  end
end

local function copy_path_with_line(is_absolute)
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return vim.notify("Buffer is not backed by a file", vim.log.levels.WARN)
  end
  local modifier = is_absolute and ":p" or ":~:."
  local path = vim.fs.normalize(vim.fn.fnamemodify(name, modifier))
  write_clipboard(("%s#L%d"):format(path, vim.api.nvim_win_get_cursor(0)[1]), nil, nil, true)
end

local code_lang = {
  bash = "sh",
  javascript = "js",
  javascriptreact = "jsx",
  typescript = "ts",
  typescriptreact = "tsx",
}

local function exit_visual()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
end

local function copy_selection_code_block()
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return vim.notify("Buffer is not backed by a file", vim.log.levels.WARN)
  end

  local mode = vim.fn.mode()
  local from, to
  if mode == "v" or mode == "V" or mode == "\22" then
    from, to = vim.fn.line("v"), vim.fn.line(".")
  else
    from = vim.api.nvim_buf_get_mark(0, "<")[1]
    to = vim.api.nvim_buf_get_mark(0, ">")[1]
  end
  if from < 1 or to < 1 then
    return vim.notify("No selection to copy", vim.log.levels.WARN)
  end
  if from > to then
    from, to = to, from
  end

  local lines = vim.api.nvim_buf_get_lines(0, from - 1, to, false)
  local lang = code_lang[vim.bo.filetype] or (vim.bo.filetype ~= "" and vim.bo.filetype or "text")
  local line = from == to and from or ("%d-%d"):format(from, to)
  local block = ('```%s filename="%s" line=%s\n%s\n```'):format(
    lang,
    vim.fs.normalize(vim.fn.fnamemodify(name, ":~:.")),
    line,
    table.concat(lines, "\n")
  )
  write_clipboard(block, nil, nil, true)
  exit_visual()
end

local function clipboard_yank(notify_text)
  local mode = vim.fn.mode()
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
  local text = table.concat(lines, "\n")
  if mode == "V" then
    text = text .. "\n"
  end

  write_clipboard(text, lines, mode, notify_text)
  exit_visual()
end

map("n", "<leader>af", function()
  copy_path_with_line(false)
end, { desc = "Path with line" })
map("n", "<leader>aF", function()
  copy_path_with_line(true)
end, { desc = "Path with line (absolute)" })
map("x", "<leader>ac", copy_selection_code_block, { desc = "Code block" })
map("x", "<leader>ay", function()
  clipboard_yank(true)
end, { desc = "Yank selection" })
map("x", "<leader>y", function()
  clipboard_yank(false)
end, { desc = "Yank to clipboard" })
