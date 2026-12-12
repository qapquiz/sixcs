local map = vim.keymap.set

-- Move between windows using Ctrl+hjkl
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Switch buffers using Tab / Shift+Tab
map("n", "<Tab>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })

-- Send text to system clipboard asynchronously via win32yank.exe/clip.exe on WSL, or `+` register elsewhere
local function write_clipboard(text, reg_value, reg_type, notify_msg)
  vim.fn.setreg('"', reg_value or text, reg_type)

  local win32yank = vim.fn.exepath("win32yank.exe")
  local clip = vim.fn.exepath("clip.exe")
  if win32yank ~= "" then
    vim.system({ win32yank, "-i", "--crlf" }, { stdin = text }, function(result)
      if result.code ~= 0 then
        vim.schedule(function()
          vim.notify("Copy to Windows clipboard failed", vim.log.levels.ERROR)
        end)
      end
    end)
  elseif clip ~= "" then
    vim.system({ clip }, { stdin = text }, function(result)
      if result.code ~= 0 then
        vim.schedule(function()
          vim.notify("Copy to Windows clipboard failed", vim.log.levels.ERROR)
        end)
      end
    end)
  elseif vim.fn.has("clipboard") == 1 then
    vim.fn.setreg("+", reg_value or text, reg_type)
  else
    vim.notify("No system clipboard provider found (copied to unnamed register only)", vim.log.levels.WARN)
    return
  end

  if notify_msg then
    vim.notify(notify_msg)
  end
end

local function copy_path_with_line(is_absolute)
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return vim.notify("Buffer is not backed by a file", vim.log.levels.WARN)
  end
  local modifier = is_absolute and ":p" or ":~:."
  local path = vim.fs.normalize(vim.fn.fnamemodify(name, modifier))
  local ref = ("%s#L%d"):format(path, vim.api.nvim_win_get_cursor(0)[1])
  write_clipboard(ref, nil, nil, ref)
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

local function code_fence(lines)
  local max_ticks = 0
  for _, l in ipairs(lines) do
    for ticks in l:gmatch("`+") do
      if #ticks > max_ticks then
        max_ticks = #ticks
      end
    end
  end
  return string.rep("`", math.max(3, max_ticks + 1))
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
  local relpath = vim.fs.normalize(vim.fn.fnamemodify(name, ":~:."))
  local line = from == to and tostring(from) or ("%d-%d"):format(from, to)
  local fence = code_fence(lines)
  local block = ('%s%s filename="%s" line=%s\n%s\n%s'):format(
    fence,
    lang,
    relpath,
    line,
    table.concat(lines, "\n"),
    fence
  )
  write_clipboard(block, nil, nil, ("Copied code block (%s#L%s)"):format(relpath, line))
  exit_visual()
end

local function clipboard_yank(notify)
  local mode = vim.fn.mode()
  local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
  local text = table.concat(lines, "\n")
  if mode == "V" then
    text = text .. "\n"
  end

  local msg = notify and ("Copied %d %s"):format(#lines, #lines == 1 and "line" or "lines") or nil
  write_clipboard(text, lines, mode, msg)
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
