local M = {}

local ns = vim.api.nvim_create_namespace("sixcs_dashboard")

local HEADER = {
  "  ___   ___   ___   ___   ___   ___ ",
  " / __| / __| / __| / __| / __| / __|",
  "| (__ | (__ | (__ | (__ | (__ | (__ ",
  " \\___| \\___| \\___| \\___| \\___| \\___|",
}

local MAX_RECENT = 5

local function is_valid_file(path)
  local stat = vim.uv.fs_stat(path)
  return stat ~= nil and stat.type == "file"
end

local function collect_recent_files()
  local cwd = vim.fs.normalize(vim.uv.cwd() or "")
  local cwd_prefix = cwd:sub(-1) == "/" and cwd or (cwd .. "/")
  local seen = {}
  local cwd_files = {}
  local global_files = {}

  for _, raw in ipairs(vim.v.oldfiles or {}) do
    local path = vim.fs.normalize(raw)
    if not seen[path] and is_valid_file(path) then
      seen[path] = true
      if cwd ~= "" and path:sub(1, #cwd_prefix) == cwd_prefix then
        if #cwd_files < MAX_RECENT then
          table.insert(cwd_files, {
            path = path,
            label = path:sub(#cwd_prefix + 1),
          })
        end
      elseif #global_files < MAX_RECENT then
        table.insert(global_files, {
          path = path,
          label = vim.fn.fnamemodify(path, ":~"),
        })
      end
      if #cwd_files >= MAX_RECENT then
        break
      end
    end
  end

  if #cwd_files > 0 then
    return cwd_files
  end
  return global_files
end

local function truncate_left(text, max_width)
  if vim.fn.strdisplaywidth(text) <= max_width then
    return text
  end
  if max_width <= 1 then
    return "…"
  end
  local chars = vim.fn.strcharpart(text, vim.fn.strchars(text) - (max_width - 1))
  while vim.fn.strdisplaywidth("…" .. chars) > max_width and #chars > 0 do
    chars = vim.fn.strcharpart(chars, 1)
  end
  return "…" .. chars
end

local function get_footer()
  local v = vim.version()
  local parts = { ("Neovim %d.%d.%d"):format(v.major, v.minor, v.patch) }
  local ok, lazy = pcall(require, "lazy")
  if ok then
    local stats = lazy.stats()
    table.insert(parts, ("%d/%d plugins"):format(stats.loaded, stats.count))
    if stats.startuptime and stats.startuptime > 0 then
      table.insert(parts, ("%.1fms"):format(stats.startuptime))
    end
  end
  return table.concat(parts, " · ")
end

local function open_file(path)
  vim.cmd.edit(vim.fn.fnameescape(path))
end

local function render(buf, win, items)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_win_is_valid(win) then
    return {}
  end

  local ok_icons, devicons = pcall(require, "nvim-web-devicons")
  local win_w = vim.api.nvim_win_get_width(win)
  local win_h = vim.api.nvim_win_get_height(win)
  local max_block_w = math.min(54, math.max(24, win_w - 4))
  local content_w = 28
  for i, item in ipairs(items) do
    local w = vim.fn.strdisplaywidth(tostring(i) .. "  " .. item.label) + (ok_icons and 2 or 0)
    if w > content_w then
      content_w = w
    end
  end
  local block_w = math.min(max_block_w, content_w)
  local block_pad = string.rep(" ", math.max(0, math.floor((win_w - block_w) / 2)))

  local lines = {}
  local highlights = {}
  local item_rows = {}

  local function add_line(text, hls)
    table.insert(lines, text)
    local row = #lines - 1
    if hls then
      for _, h in ipairs(hls) do
        table.insert(highlights, { row = row, col = h[1], end_col = h[2], hl = h[3] })
      end
    end
    return row
  end

  local header_w = vim.fn.strdisplaywidth(HEADER[1])
  local header_pad = string.rep(" ", math.max(0, math.floor((win_w - header_w) / 2)))
  for _, line in ipairs(HEADER) do
    local text = header_pad .. line
    add_line(text, { { #header_pad, #text, "Title" } })
  end

  add_line("")
  add_line("")

  local heading = "Recent Files"
  add_line(block_pad .. heading, { { #block_pad, #block_pad + #heading, "Comment" } })
  add_line("")

  if #items == 0 then
    local empty = "No recent files"
    add_line(block_pad .. empty, { { #block_pad, #block_pad + #empty, "Comment" } })
  else
    for i, item in ipairs(items) do
      local key = tostring(i)
      local icon, icon_hl = "", nil
      if ok_icons then
        local fname = vim.fs.basename(item.path)
        local ext = vim.fn.fnamemodify(fname, ":e")
        local ic, hl = devicons.get_icon(fname, ext, { default = true })
        if ic then
          icon = ic .. " "
          icon_hl = hl
        end
      end

      local prefix = block_pad .. key .. "  " .. icon
      local max_label_w = math.max(10, block_w - vim.fn.strdisplaywidth(key .. "  " .. icon))
      local label = truncate_left(item.label, max_label_w)
      local text = prefix .. label

      local hls = {
        { #block_pad, #block_pad + #key, "Number" },
      }
      if icon_hl and #icon > 0 then
        local icon_start = #block_pad + #key + 2
        table.insert(hls, { icon_start, icon_start + #icon, icon_hl })
      end

      local dir_part = label:match("^(.*/)")
      if dir_part then
        table.insert(hls, { #prefix, #prefix + #dir_part, "Comment" })
        table.insert(hls, { #prefix + #dir_part, #text, "Normal" })
      else
        table.insert(hls, { #prefix, #text, "Normal" })
      end

      local row = add_line(text, hls)
      table.insert(item_rows, { row = row + 1, col = #block_pad, path = item.path })
    end
  end

  add_line("")
  add_line("")

  local footer = get_footer()
  local footer_pad = string.rep(" ", math.max(0, math.floor((win_w - vim.fn.strdisplaywidth(footer)) / 2)))
  add_line(footer_pad .. footer, { { #footer_pad, #footer_pad + #footer, "Comment" } })

  local top_pad = math.max(0, math.floor((win_h - #lines) / 2))
  if top_pad > 0 then
    local padded = {}
    for _ = 1, top_pad do
      table.insert(padded, "")
    end
    vim.list_extend(padded, lines)
    lines = padded
    for _, h in ipairs(highlights) do
      h.row = h.row + top_pad
    end
    for _, r in ipairs(item_rows) do
      r.row = r.row + top_pad
    end
  end

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false

  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for _, h in ipairs(highlights) do
    vim.api.nvim_buf_set_extmark(buf, ns, h.row, h.col, {
      end_col = h.end_col,
      hl_group = h.hl,
    })
  end

  return item_rows
end

function M.open()
  if vim.bo[0].filetype == "sixcs_dashboard" then
    return
  end

  local win = vim.api.nvim_get_current_win()
  local saved_wo = {
    number = vim.wo[win].number,
    relativenumber = vim.wo[win].relativenumber,
    cursorline = vim.wo[win].cursorline,
    signcolumn = vim.wo[win].signcolumn,
    foldcolumn = vim.wo[win].foldcolumn,
    list = vim.wo[win].list,
    wrap = vim.wo[win].wrap,
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].buflisted = false
  vim.bo[buf].filetype = "sixcs_dashboard"

  vim.api.nvim_win_set_buf(win, buf)

  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].cursorline = true
  vim.wo[win].signcolumn = "no"
  vim.wo[win].foldcolumn = "0"
  vim.wo[win].list = false
  vim.wo[win].wrap = false

  local items = collect_recent_files()
  local item_rows = render(buf, win, items)
  vim.wo[win].cursorline = #item_rows > 0

  local function move(delta)
    if #item_rows == 0 then
      return
    end
    local cur = vim.api.nvim_win_get_cursor(0)[1]
    local idx = 1
    for i, r in ipairs(item_rows) do
      if r.row == cur then
        idx = ((i - 1 + delta) % #item_rows) + 1
        break
      end
    end
    local target = item_rows[idx]
    vim.api.nvim_win_set_cursor(0, { target.row, target.col })
  end

  if #item_rows > 0 then
    vim.api.nvim_win_set_cursor(win, { item_rows[1].row, item_rows[1].col })
  end

  local function bmap(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { buffer = buf, nowait = true, silent = true, desc = desc })
  end

  bmap("j", function()
    move(1)
  end, "Next recent file")
  bmap("<Down>", function()
    move(1)
  end, "Next recent file")
  bmap("k", function()
    move(-1)
  end, "Previous recent file")
  bmap("<Up>", function()
    move(-1)
  end, "Previous recent file")
  bmap("<CR>", function()
    local cur = vim.api.nvim_win_get_cursor(0)[1]
    for _, r in ipairs(item_rows) do
      if r.row == cur then
        open_file(r.path)
        return
      end
    end
  end, "Open recent file")
  bmap("q", function()
    if #vim.fn.getbufinfo({ buflisted = 1 }) == 0 then
      vim.cmd("qa")
    else
      vim.cmd("b#")
    end
  end, "Quit")

  for i, item in ipairs(items) do
    bmap(tostring(i), function()
      open_file(item.path)
    end, "Open recent file " .. i)
  end

  local grp = vim.api.nvim_create_augroup("sixcs_dashboard_buf_" .. buf, { clear = true })

  local function rerender()
    if vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
      local cur = vim.api.nvim_win_get_cursor(win)[1]
      local cur_idx = 1
      for i, r in ipairs(item_rows) do
        if r.row == cur then
          cur_idx = i
          break
        end
      end
      item_rows = render(buf, win, items)
      if item_rows[cur_idx] then
        vim.api.nvim_win_set_cursor(win, { item_rows[cur_idx].row, item_rows[cur_idx].col })
      end
    end
  end

  vim.api.nvim_create_autocmd("VimResized", {
    group = grp,
    callback = rerender,
  })

  vim.api.nvim_create_autocmd("User", {
    group = grp,
    pattern = "LazyVimStarted",
    once = true,
    callback = rerender,
  })

  vim.api.nvim_create_autocmd("BufWinLeave", {
    group = grp,
    buffer = buf,
    once = true,
    callback = function()
      if vim.api.nvim_win_is_valid(win) then
        for k, v in pairs(saved_wo) do
          vim.wo[win][k] = v
        end
      end
      pcall(vim.api.nvim_del_augroup_by_id, grp)
    end,
  })
end

local function should_open()
  if vim.fn.argc() > 0 or #vim.api.nvim_list_uis() == 0 then
    return false
  end
  local buf = vim.api.nvim_get_current_buf()
  if vim.api.nvim_buf_get_name(buf) ~= "" or vim.bo[buf].buftype ~= "" or vim.bo[buf].modified then
    return false
  end
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  return #lines == 1 and lines[1] == ""
end

vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("sixcs_dashboard", { clear = true }),
  callback = function()
    if should_open() then
      local old_buf = vim.api.nvim_get_current_buf()
      M.open()
      if vim.api.nvim_buf_is_valid(old_buf) and old_buf ~= vim.api.nvim_get_current_buf() then
        pcall(vim.api.nvim_buf_delete, old_buf, { force = true })
      end
    end
  end,
})

vim.api.nvim_create_user_command("Dashboard", M.open, { desc = "Open dashboard" })

return M
