-- Keymaps matching the VS Code setup. Loaded by LazyVim on the VeryLazy event.
local map = vim.keymap.set

-- Free up Space f / Space d / Space x: drop LazyVim's file-find, profiler and errors/quickfix entries.
-- (Space Space still finds files.)
for _, m in ipairs(vim.api.nvim_get_keymap("n")) do
  if m.lhs:match("^ f.") or m.lhs:match("^ dp") or m.lhs:match("^ x.") then
    pcall(vim.keymap.del, "n", m.lhs)
  end
end

local function in_tree()
  return vim.bo.filetype == "neo-tree"
end

-- Space e: toggle focus between the file tree and the file you were in
map("n", "<leader>e", function()
  if in_tree() then vim.cmd("wincmd p") else vim.cmd("Neotree focus") end
end, { desc = "Toggle file tree focus" })

-- Space f: find any file in the project by name (replaces Space Space)
map("n", "<leader>f", function() Snacks.picker.files({ cwd = vim.uv.cwd() }) end, { desc = "Find file" })
pcall(vim.keymap.del, "n", "<leader><space>")

-- Space n: LazyVim's notification history is removed; the key is free.
pcall(vim.keymap.del, "n", "<leader>n")

-- Space s: save the current file. LazyVim's Space s search entries are dropped so it saves with no wait.
for _, m in ipairs(vim.api.nvim_get_keymap("n")) do
  if m.lhs:match("^ s.") then pcall(vim.keymap.del, "n", m.lhs) end
end
map("n", "<leader>s", "<cmd>update<cr>", { desc = "Save file" })

-- Space w: save and close the current file
map("n", "<leader>w", function()
  vim.cmd("silent! update")
  Snacks.bufdelete()
end, { desc = "Save and close file" })

-- Ctrl+w: close the current file (asks if there are unsaved changes)
map("n", "<C-w>", function() Snacks.bufdelete() end, { desc = "Close file" })
-- In insert mode: refuse to close an unsaved file, just say so
map("i", "<C-w>", function()
  if vim.bo.modified then
    vim.notify("File not saved yet. Press Esc to save it first.", vim.log.levels.WARN)
  else
    vim.cmd("stopinsert")
    Snacks.bufdelete()
  end
end, { desc = "Close file (warns if unsaved)" })

-- Space d / Space h: split the editor
map("n", "<leader>d", "<cmd>vsplit<cr>", { desc = "Split right (vertical)" })
map("n", "<leader>h", "<cmd>split<cr>", { desc = "Split down (horizontal)" })

-- Ctrl+Tab / Ctrl+Shift+Tab: next / previous tab in tab-bar order
map("n", "<C-Tab>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next tab" })
map("n", "<C-S-Tab>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Previous tab" })

-- Alt+Left / Alt+Right: back / forward through where you have been
map("n", "<M-Left>", "<C-o>", { desc = "Go back" })
map("n", "<M-Right>", "<C-i>", { desc = "Go forward" })
map({ "n", "x" }, "r", "<C-o>", { nowait = true, desc = "Go back" })
map({ "n", "x" }, "t", "<C-i>", { nowait = true, desc = "Go forward" })

-- Workspaces (tab pages). Space 1-9 goes to workspace N, creating it if needed.
for n = 1, 10 do
  map("n", "<leader>" .. n % 10, function()
    while vim.fn.tabpagenr("$") < n do vim.cmd("tabnew") end
    vim.cmd(n .. "tabnext")
  end, { desc = "Workspace " .. n })
end
map("n", "<leader>[", "<cmd>tabprevious<cr>", { desc = "Previous workspace" })
map("n", "<leader>]", "<cmd>tabnext<cr>", { desc = "Next workspace" })
map("n", "<leader>,", function()
  if vim.fn.tabpagenr("$") == 1 then
    vim.notify("This is the only workspace", vim.log.levels.WARN)
  else
    vim.cmd("tabclose")
  end
end, { desc = "Close workspace" })
-- Space z: list open files (LazyVim had this on Space ,)
map("n", "<leader>z", function() Snacks.picker.buffers() end, { desc = "Buffers" })

-- VS Code-style code navigation (needs the file's language server running)
local function lsp_or(method, picker, fallback)
  return function()
    if #vim.lsp.get_clients({ bufnr = 0, method = method }) > 0 then
      Snacks.picker[picker]()
    else
      vim.notify("No language server for this file yet", vim.log.levels.WARN)
      if fallback then vim.cmd("normal! " .. fallback) end
    end
  end
end
map("n", "<F12>", lsp_or("textDocument/definition", "lsp_definitions", "gd"), { desc = "Go to definition" })
map("n", "<S-F12>", lsp_or("textDocument/references", "lsp_references"), { desc = "Find references" })
map("n", "<F24>", lsp_or("textDocument/references", "lsp_references"), { desc = "Find references" })
map("n", "<F2>", vim.lsp.buf.rename, { desc = "Rename symbol" })

-- Shift+J / Shift+K: down / up 10 lines (replaces Vim's join-lines and LSP hover;
-- join is still :join, hover docs are on gh)
map({ "n", "x" }, "J", "10j", { desc = "Down 10 lines" })
map({ "n", "x" }, "K", "10k", { desc = "Up 10 lines" })
map({ "n", "x" }, "-", "10j", { desc = "Down 10 lines" })
map({ "n", "x" }, "=", "10k", { desc = "Up 10 lines" })

-- Ctrl+H / Ctrl+L move between windows in visual mode too, same as normal mode.
-- The selection stays highlighted in the window you left; coming back to that
-- window selects it again (as if you never left visual mode).
local kept_ns = vim.api.nvim_create_namespace("kept_selection")
local function leave_visual(dir)
  return function()
    local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
    local mode = vim.fn.mode()
    local regions = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
    vim.api.nvim_buf_clear_namespace(buf, kept_ns, 0, -1)
    for _, r in ipairs(regions) do
      local s, e = r[1], r[2]
      vim.api.nvim_buf_set_extmark(buf, kept_ns, s[2] - 1, s[3] - 1, {
        end_row = e[2] - 1,
        end_col = math.min(e[3], #vim.fn.getline(e[2])),
        hl_group = "Visual",
        hl_eol = mode == "V",
        priority = 200,
      })
    end
    vim.cmd("normal! \27") -- leave visual mode (sets the marks gv uses)
    vim.api.nvim_create_autocmd("WinEnter", {
      group = vim.api.nvim_create_augroup("kept_selection_" .. win, { clear = true }),
      callback = function()
        if vim.api.nvim_get_current_win() ~= win then return end
        vim.api.nvim_buf_clear_namespace(buf, kept_ns, 0, -1)
        vim.cmd("normal! gv")
        return true -- run once
      end,
    })
    vim.cmd("wincmd " .. dir)
  end
end
map("x", "<C-h>", leave_visual("h"), { desc = "Go to Left Window (keep selection)" })
map("x", "<C-l>", leave_visual("l"), { desc = "Go to Right Window (keep selection)" })

vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Neogit" })
pcall(vim.keymap.del, "n", "<leader>gG")

-- [ jumps down to the next blank line and ] jumps up to the previous one (the reverse of Shift+[ and Shift+]).
-- Any other shortcut that starts with [ or ] (next hunk, next error, ...) moves to
-- Shift: ]h becomes }h. With nothing else starting with [ or ], Vim never waits
-- for a second key and which-key has nothing to show.
local bracket_modes = { n = true, x = true, o = true, v = true }
local function shifted_lhs(lhs)
  if type(lhs) ~= "string" or #lhs < 2 then return nil end
  local first = lhs:sub(1, 1)
  if first == "[" then return "{" .. lhs:sub(2) end
  if first == "]" then return "}" .. lhs:sub(2) end
end
local function all_bracket_modes(modes)
  for _, m in ipairs(type(modes) == "table" and modes or { modes }) do
    if not bracket_modes[m] then return false end
  end
  return true
end

local keymap_set = vim.keymap.set
vim.keymap.set = function(modes, lhs, rhs, opts)
  local moved = all_bracket_modes(modes) and shifted_lhs(lhs)
  return keymap_set(modes, moved or lhs, rhs, opts)
end

local function move_bracket_maps(buf)
  for mode in pairs({ n = true, x = true, o = true }) do
    local list = buf and vim.api.nvim_buf_get_keymap(buf, mode) or vim.api.nvim_get_keymap(mode)
    for _, m in ipairs(list) do
      local lhs = shifted_lhs(m.lhs)
      if lhs then
        local opts = { desc = m.desc, silent = m.silent == 1, nowait = m.nowait == 1, expr = m.expr == 1, remap = m.noremap == 0, buffer = buf }
        pcall(keymap_set, mode, lhs, m.callback or m.rhs, opts)
        pcall(vim.keymap.del, mode, m.lhs, { buffer = buf })
      end
    end
  end
end

move_bracket_maps(nil)
for _, b in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(b) then move_bracket_maps(b) end
end
vim.api.nvim_create_autocmd({ "BufEnter", "LspAttach", "FileType" }, {
  group = vim.api.nvim_create_augroup("brackets_to_shift", { clear = true }),
  callback = function(a)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(a.buf) then move_bracket_maps(a.buf) end
    end)
  end,
})

keymap_set({ "n", "x", "o" }, "[", "}", { nowait = true, desc = "Next blank line" })
keymap_set({ "n", "x", "o" }, "]", "{", { nowait = true, desc = "Previous blank line" })


-- Shift+H / Shift+L: previous / next tab, stopping at the first and last tab (no wrap-around).
local function step_tab(delta)
  local ok, bufferline = pcall(require, "bufferline")
  if not ok then return end
  local elements = bufferline.get_elements().elements
  local current = vim.api.nvim_get_current_buf()
  for i, element in ipairs(elements) do
    if element.id == current then
      local target = elements[i + delta]
      if target then vim.api.nvim_set_current_buf(target.id) end
      return
    end
  end
end
map("n", "<S-h>", function() step_tab(-1) end, { desc = "Previous tab (stops at first)" })
map("n", "<S-l>", function() step_tab(1) end, { desc = "Next tab (stops at last)" })
map({ "n", "x" }, "<Tab>", function() step_tab(-1) end, { desc = "Previous tab (stops at first)" })
map({ "n", "x" }, "q", function() step_tab(1) end, { nowait = true, desc = "Next tab (stops at last)" })
keymap_set("n", "<C-i>", "<C-i>", { desc = "Jump forward" })
keymap_set("n", "Q", "q", { desc = "Record macro" })

-- Space+r / Space+t: previous / next tab, same as Shift+H / Shift+L (left hand only)
map("n", "<leader>r", function() step_tab(-1) end, { desc = "Previous tab (stops at first)" })
map("n", "<leader>t", function() step_tab(1) end, { desc = "Next tab (stops at last)" })

-- Space+i: bring back the last file tab you closed (like Ctrl+Shift+T in a browser).
-- Press it again to keep going back through closed files, newest first.
local closed_files = {}
vim.api.nvim_create_autocmd("BufDelete", {
  group = vim.api.nvim_create_augroup("remember_closed_files", { clear = true }),
  callback = function(ev)
    local name = vim.api.nvim_buf_get_name(ev.buf)
    if name == "" or vim.bo[ev.buf].buftype ~= "" or vim.fn.filereadable(name) == 0 then return end
    local pos = vim.api.nvim_buf_get_mark(ev.buf, '"')
    closed_files = vim.tbl_filter(function(f) return f.name ~= name end, closed_files)
    table.insert(closed_files, { name = name, pos = pos })
  end,
})
map("n", "<leader>i", function()
  while #closed_files > 0 do
    local f = table.remove(closed_files)
    local buf = vim.fn.bufnr(f.name)
    if buf == -1 or not vim.bo[buf].buflisted then
      vim.cmd("edit " .. vim.fn.fnameescape(f.name))
      pcall(vim.api.nvim_win_set_cursor, 0, f.pos)
      return
    end
  end
  vim.notify("No closed files to bring back", vim.log.levels.INFO)
end, { desc = "Reopen closed file" })
