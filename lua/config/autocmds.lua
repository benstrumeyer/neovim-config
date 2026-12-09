-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Leaving insert mode saves the file (real files only).
vim.api.nvim_create_autocmd("InsertLeave", {
  group = vim.api.nvim_create_augroup("save_on_insert_leave", { clear = true }),
  callback = function(ev)
    local b = ev.buf
    local name = vim.api.nvim_buf_get_name(b)
    local cwd = vim.fn.getcwd() .. "/"
    -- Only files inside the project you opened, never binary files
    if vim.bo[b].modified and vim.bo[b].buftype == "" and name ~= ""
      and name:sub(1, #cwd) == cwd and not vim.bo[b].binary
      and not name:match("%.nib$") and not name:match("%.plist$") then
      vim.api.nvim_buf_call(b, function() vim.cmd("silent! update") end)
    end
  end,
})

-- No format-on-save for these file types
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("no_autoformat", { clear = true }),
  pattern = { "cs", "sh", "bash", "terraform", "hcl", "sql", "csv", "markdown", "markdown.mdx" },
  callback = function() vim.b.autoformat = false end,
})

-- No spell-check squiggles in markdown or text (LazyVim turns spell on for them)
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("no_spell_markdown", { clear = true }),
  pattern = { "markdown", "markdown.mdx", "text", "gitcommit" },
  callback = function() vim.opt_local.spell = false end,
})

-- Yanks go to the system clipboard; text copied in other apps is ready for p when Neovim regains focus.
-- Deletes and changes never touch the system clipboard.
local clipboard_sync = vim.api.nvim_create_augroup("yank_to_system_clipboard", { clear = true })
local last_clipboard_text = nil

vim.api.nvim_create_autocmd("TextYankPost", {
  group = clipboard_sync,
  callback = function()
    if vim.v.event.operator == "y" and vim.v.event.regname == "" then
      vim.fn.setreg("+", vim.v.event.regcontents, vim.v.event.regtype)
      last_clipboard_text = vim.fn.getreg("+")
    end
  end,
})

vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained" }, {
  group = clipboard_sync,
  callback = function()
    local ok, text = pcall(vim.fn.getreg, "+")
    if ok and text ~= "" and text ~= last_clipboard_text then
      vim.fn.setreg('"', text, vim.fn.getregtype("+"))
      last_clipboard_text = text
    end
  end,
})

local function detect(buf)
  if not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].buftype ~= "" or vim.bo[buf].filetype ~= "" then return end
  if vim.api.nvim_buf_get_name(buf) == "" then return end
  local ft = vim.filetype.match({ buf = buf })
  if ft then vim.bo[buf].filetype = ft end
end
vim.api.nvim_create_autocmd({ "BufWinEnter", "BufEnter" }, {
  group = vim.api.nvim_create_augroup("color_previewed_files", { clear = true }),
  callback = function(ev) vim.schedule(function() detect(ev.buf) end) end,
})

-- Entering a Claude pane (by click or window move) goes straight to insert mode,
-- so typing and mouse scrolling work at once without pressing i.
vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
  group = vim.api.nvim_create_augroup("claude_pane_insert_on_enter", { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "terminal" then return end
    if not vim.api.nvim_buf_get_name(ev.buf):lower():find("claude", 1, true) then return end
    vim.schedule(function()
      if vim.api.nvim_get_current_buf() == ev.buf and vim.fn.mode() ~= "t" then
        vim.cmd("startinsert")
      end
    end)
  end,
})

-- The wheel over a Claude pane scrolls Claude itself, focused or not, without moving focus.
for key, button in pairs({ ["<ScrollWheelUp>"] = 64, ["<ScrollWheelDown>"] = 65 }) do
  vim.keymap.set({ "n", "x", "i", "t" }, key, function()
    local mouse = vim.fn.getmousepos()
    if mouse.winid == 0 then return key end
    local buf = vim.api.nvim_win_get_buf(mouse.winid)
    -- A focused Claude pane in terminal mode already gets the wheel from Neovim.
    local focused = mouse.winid == vim.api.nvim_get_current_win() and vim.fn.mode() == "t"
    if focused or vim.bo[buf].buftype ~= "terminal"
      or not vim.api.nvim_buf_get_name(buf):lower():find("claude", 1, true) then
      return key
    end
    local row = mouse.winrow - vim.fn.getwininfo(mouse.winid)[1].winbar
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(buf) then return end
      local report = ("\27[<%d;%d;%dM"):format(button, math.max(mouse.wincol, 1), math.max(row, 1))
      pcall(vim.api.nvim_chan_send, vim.bo[buf].channel, report)
    end)
    return ""
  end, { expr = true, desc = "Scroll the Claude pane under the mouse" })
end

-- Clicking or dragging on a Claude pane goes to Claude even before the pane is in insert mode,
-- so one drag from anywhere highlights and copies the way it does in a plain terminal.
local mouse_keys = {
  ["<LeftMouse>"] = { 0, "M" },
  ["<2-LeftMouse>"] = { 0, "M" },
  ["<3-LeftMouse>"] = { 0, "M" },
  ["<4-LeftMouse>"] = { 0, "M" },
  ["<LeftDrag>"] = { 32, "M" },
  ["<LeftRelease>"] = { 0, "m" },
}
-- The window whose drag started here. Neovim never saw that press, so the drag and release
-- must be sent from here too, or the highlight restarts at the first drag point.
local dragging
for key, event in pairs(mouse_keys) do
  vim.keymap.set({ "n", "x", "i", "t" }, key, function()
    local mouse = vim.fn.getmousepos()
    local press = key:find("Mouse", 1, true) ~= nil
    if press then dragging = nil end
    local win = dragging
    if not win then
      -- line is 0 on window borders, bars and status lines: leave those to Neovim.
      if not press or mouse.winid == 0 or mouse.line == 0 then return key end
      win = mouse.winid
    end
    if not vim.api.nvim_win_is_valid(win) then return key end
    local buf = vim.api.nvim_win_get_buf(win)
    if not dragging then
      local focused = win == vim.api.nvim_get_current_win() and vim.fn.mode() == "t"
      if focused or vim.bo[buf].buftype ~= "terminal"
        or not vim.api.nvim_buf_get_name(buf):lower():find("claude", 1, true) then
        return key
      end
    end
    dragging = key ~= "<LeftRelease>" and win or nil
    -- Measured from the pane, and kept inside it when the drag strays outside.
    local info = vim.fn.getwininfo(win)[1]
    local col = math.min(math.max(mouse.screencol - info.wincol + 1, 1), info.width)
    local row = math.min(math.max(mouse.screenrow - info.winrow + 1 - info.winbar, 1), info.height)
    vim.schedule(function()
      if not vim.api.nvim_win_is_valid(win) then return end
      vim.api.nvim_set_current_win(win)
      vim.cmd("startinsert")
      local report = ("\27[<%d;%d;%d%s"):format(event[1], col, row, event[2])
      pcall(vim.api.nvim_chan_send, vim.bo[buf].channel, report)
    end)
    return ""
  end, { expr = true, desc = "Click or drag in the Claude pane under the mouse" })
end

-- Mouse selection in every other pane; nothing is copied until Cmd+C (Mac) or Ctrl+C (Windows). These handlers
-- wrap the ones above, so the Claude pane behaves as before.
do
  local function claude(buf)
    return vim.bo[buf].buftype == "terminal" and vim.api.nvim_buf_get_name(buf):lower():find("claude", 1, true) ~= nil
  end
  local function visual() return vim.fn.mode():match("^[vV\22]") ~= nil end

  -- A terminal app such as LazyGit takes the mouse itself, so a drag over it is selected from here.
  local press, selecting

  for _, key in ipairs({ "<LeftMouse>", "<2-LeftMouse>", "<3-LeftMouse>", "<4-LeftMouse>", "<LeftDrag>", "<LeftRelease>" }) do
    local previous = vim.fn.maparg(key, "n", false, true).callback
    vim.keymap.set({ "n", "x", "i", "t" }, key, function()
      local mouse = vim.fn.getmousepos()
      if key == "<LeftDrag>" then
        if not selecting and press and vim.fn.mode() == "t" and mouse.winid == press.winid
          and press.winid == vim.api.nvim_get_current_win() and not claude(0) then
          selecting = press
        end
        if selecting then
          local from = selecting
          vim.schedule(function()
            if vim.fn.mode() == "t" or mouse.winid ~= from.winid or mouse.line == 0
              or vim.api.nvim_get_current_win() ~= from.winid then return end
            if not visual() then
              pcall(vim.api.nvim_win_set_cursor, 0, { from.line, from.column - 1 })
              vim.cmd("normal! v")
            end
            pcall(vim.api.nvim_win_set_cursor, 0, { mouse.line, mouse.column - 1 })
          end)
          -- Leaves terminal mode first; the selection is drawn once that has happened.
          return vim.fn.mode() == "t" and "<C-\\><C-n>" or ""
        end
      elseif key == "<LeftRelease>" then
        local terminal = selecting
        press, selecting = nil, nil
        if terminal then return "" end
      else
        selecting = nil
        press = mouse.line > 0 and mouse or nil
      end

      return previous()
    end, { expr = true, desc = "Mouse selection in every pane" })
  end

  -- Windows copies with Ctrl+C, the Mac with Cmd+C; on the Mac, Ctrl+C keeps its usual meaning.
  local windows = vim.fn.has("win32") == 1 or vim.fn.has("wsl") == 1
  local copy = windows and "<C-c>" or "<D-c>"
  vim.keymap.set("x", copy, function()
    -- A terminal pane goes back to typing once its text is copied.
    return vim.bo.buftype == "terminal" and "ya" or "y"
  end, { expr = true, desc = "Copy the selection" })
  -- With nothing selected, Cmd+C does nothing instead of starting a change like a plain c.
  if not windows then
    vim.keymap.set({ "n", "i" }, "<D-c>", "<Nop>", { desc = "Nothing to copy" })
  end
end
