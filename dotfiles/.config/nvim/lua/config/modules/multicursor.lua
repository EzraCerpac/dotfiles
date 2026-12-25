-- Native multicursor helpers for Neovim 0.13+.
-- Extra cursors are extmarks in the "nvim.multicursor" namespace (:help mcursor-api).
-- Built-in keys stay as they are: Q, zq, gQ, ]C/[C, q=, <C-L>, <C-LeftMouse>.

local M = {}

local ns = vim.api.nvim_create_namespace("nvim.multicursor")

-- Search pattern used by the last <C-n>, per buffer.
local patterns = {}

local function cursor()
  return vim.api.nvim_win_get_cursor(0) -- {row 1-based, col 0-based}
end

--- True if the current buffer has extra cursors.
function M.active()
  return #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, { limit = 1 }) > 0
end

local function has_cursor(row, col)
  for _, m in ipairs(vim.api.nvim_buf_get_extmarks(0, ns, { row - 1, 0 }, { row - 1, -1 }, {})) do
    if m[3] == col then
      return true
    end
  end
  return false
end

local function add_cursor(row, col)
  if row >= 1 and not has_cursor(row, col) then
    vim.api.nvim_buf_set_extmark(0, ns, row - 1, col, {})
  end
end

local function add_at_cursor()
  local c = cursor()
  add_cursor(c[1], c[2])
end

--- Remove every extra cursor in the current buffer.
function M.clear()
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
  patterns[vim.api.nvim_get_current_buf()] = nil
end

-- \<...>\> around a keyword, plain literal otherwise.
local function word_pattern(word)

  local is_keyword = vim.fn.match(word, "^\\k\\+$") == 0
  local pat = "\\V" .. vim.fn.escape(word, "\\")
  if is_keyword then
    pat = "\\<" .. pat .. "\\>"
  end
  return pat
end

local function literal_pattern(text)
  return "\\V" .. vim.fn.escape(text, "\\")
end

-- Start column (0-based) of the keyword under the cursor, or nil.
local function keyword_start()
  local row, col = unpack(cursor())
  local line = vim.api.nvim_get_current_line()
  local here = line:sub(col + 1)
  if vim.fn.match(here, "\\k") ~= 0 then
    return nil
  end
  local s = col
  while s > 0 and vim.fn.match(line:sub(s, s), "\\k") == 0 do
    s = s - 1
  end
  return row, s
end

-- Find the next match of `pattern` after the cursor that has no extra cursor yet.
-- Wraps around the buffer. Returns {row, col0} or nil.
local function next_free_match(pattern)
  local origin = cursor()
  local guard = 0
  while guard < 10000 do
    guard = guard + 1
    local p = vim.fn.searchpos(pattern, "Wn")
    if p[1] == 0 then
      p = vim.fn.searchpos(pattern, "wn")
    end
    if p[1] == 0 then
      return nil
    end
    local row, col = p[1], p[2] - 1
    if row == origin[1] and col == origin[2] then
      return nil -- wrapped all the way around
    end
    if not has_cursor(row, col) then
      return { row, col }
    end
    vim.api.nvim_win_set_cursor(0, { row, col })
  end
  return nil
end

local function add_next(pattern)
  local m = next_free_match(pattern)
  if not m then
    return false
  end
  vim.api.nvim_win_set_cursor(0, m)
  add_cursor(m[1], m[2])
  return true
end

--- <C-n> in Normal mode: first press marks the word under the cursor and the
--- next match; later presses add the next match that has no cursor yet.
function M.add_next_match()
  local buf = vim.api.nvim_get_current_buf()
  if M.active() and patterns[buf] then
    add_next(patterns[buf])
    return
  end
  local word = vim.fn.expand("<cword>")
  local row, start = keyword_start()
  if not row or word == "" then
    return
  end
  local pattern = word_pattern(word)
  vim.api.nvim_win_set_cursor(0, { row, start })
  add_cursor(row, start)
  patterns[buf] = pattern
  add_next(pattern)
end

--- <C-n> in Visual mode: mark the selection and the next occurrence of its text.
function M.add_next_match_visual()
  local mode = vim.fn.mode()
  local s = vim.fn.getpos("v")
  local e = vim.fn.getpos(".")
  local ok, chunks = pcall(vim.fn.getregion, s, e, { type = mode })
  vim.cmd("normal! \27")
  if not ok or not chunks or #chunks ~= 1 or chunks[1] == "" then
    return
  end
  local text = chunks[1]
  local pattern = literal_pattern(text)
  local buf = vim.api.nvim_get_current_buf()
  -- Start of the selection.
  local sr, sc = s[2], s[3] - 1
  local er, ec = e[2], e[3] - 1
  if sr > er or (sr == er and sc > ec) then
    sr, sc = er, ec
  end
  vim.api.nvim_win_set_cursor(0, { sr, sc })
  add_cursor(sr, sc)
  patterns[buf] = pattern
  add_next(pattern)
end

--- Add a cursor on the line above (-1) or below (1) and move there.
function M.add_vertical(dir)
  add_at_cursor()
  local count = vim.v.count1
  local key = dir < 0 and "k" or "j"
  vim.cmd("normal! " .. count .. key)
  add_at_cursor()
end

local function delegate(dir)
  local ok, ss = pcall(require, "smart-splits")
  if ok then
    if dir < 0 then
      ss.move_cursor_up()
    else
      ss.move_cursor_down()
    end
    return
  end
  vim.cmd("normal! " .. vim.v.count1 .. (dir < 0 and "\11" or "\n"))
end

function M.down()
  if M.active() then
    M.add_vertical(1)
  else
    delegate(1)
  end
end

function M.up()
  if M.active() then
    M.add_vertical(-1)
  else
    delegate(-1)
  end
end

--- Normal-mode <Esc>: clear extra cursors when a session is active,
--- otherwise keep LazyVim's Escape (clear hlsearch, stop snippet).
function M.escape()
  if M.active() then
    M.clear()
  end
  vim.cmd("noh")
  pcall(function()
    LazyVim.cmp.actions.snippet_stop()
  end)
end

-- Buffer-local mappings win over the global smart-splits.nvim <C-j>/<C-k>
-- mappings, so smart-splits keeps its own bindings untouched. The handlers
-- decide at keypress time whether a multicursor session is active.
--- <C-l>: clear extra cursors while a session is active; otherwise keep the
--- existing right-window movement (LazyVim / smart-splits.nvim).
function M.ctrl_l()
  if M.active() then
    M.clear()
    return
  end
  local ok, ss = pcall(require, "smart-splits")
  if ok then
    ss.move_cursor_right()
  else
    vim.cmd("wincmd l")
  end
end

local function map_buffer(buf)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.bo[buf].buflisted then
    return
  end
  local opts = { buffer = buf }
  vim.keymap.set({ "n", "x" }, "<C-j>", M.down, vim.tbl_extend("force", opts, { desc = "Add cursor below (multicursor) / move split down" }))
  vim.keymap.set({ "n", "x" }, "<C-k>", M.up, vim.tbl_extend("force", opts, { desc = "Add cursor above (multicursor) / move split up" }))
  vim.keymap.set("n", "<C-l>", M.ctrl_l, vim.tbl_extend("force", opts, { desc = "Clear multicursors / move split right" }))
end

function M.setup()
  local map = vim.keymap.set
  map("n", "<C-n>", M.add_next_match, { desc = "Add cursor at next match" })
  map("x", "<C-n>", M.add_next_match_visual, { desc = "Add cursor at next match" })
  map("n", "<Esc>", M.escape, { desc = "Clear multicursors / Escape and clear hlsearch" })

  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    map_buffer(buf)
  end
  vim.api.nvim_create_autocmd({ "BufAdd", "BufWinEnter" }, {
    group = vim.api.nvim_create_augroup("native_multicursor_keys", { clear = true }),
    callback = function(ev)
      map_buffer(ev.buf)
    end,
  })
end

return M
