local M = {}
local extras = {}

local function terminal()
  return require("claudecode.terminal")
end

local function buffers()
  extras = vim.tbl_filter(vim.api.nvim_buf_is_valid, extras)
  local all = {}
  local main = package.loaded["claudecode.terminal"] and terminal().get_active_terminal_bufnr()
  if main then all[#all + 1] = main end
  return vim.list_extend(all, extras)
end

local function window_here(buf)
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_buf(w) == buf then return w end
  end
end

local function any_here()
  return vim.iter(buffers()):any(function(b) return window_here(b) ~= nil end)
end

local function hide()
  for _, buf in ipairs(buffers()) do
    for _, w in ipairs(vim.fn.win_findbuf(buf)) do
      pcall(vim.api.nvim_win_close, w, false)
    end
  end
end

local function show()
  terminal().ensure_visible()
  local above = window_here(terminal().get_active_terminal_bufnr() or -1)
  for _, buf in ipairs(extras) do
    local win = window_here(buf)
    if not win and above then
      win = vim.api.nvim_open_win(buf, false, { split = "below", win = above })
    end
    above = win or above
  end
end

function M.toggle()
  if any_here() then
    hide()
  else
    show()
    local win = window_here(buffers()[1] or -1)
    if win then
      vim.api.nvim_set_current_win(win)
      vim.cmd("startinsert")
    end
  end
end

function M.new()
  show()
  local all = buffers()
  local last = window_here(all[#all] or -1)
  if not last then return end
  local buf = vim.api.nvim_create_buf(false, true)
  local win = vim.api.nvim_open_win(buf, true, { split = "below", win = last })
  local server = require("claudecode").state
  local command = require("claudecode").state.config.terminal_cmd or "claude"
  vim.fn.jobstart(command, {
    term = true,
    env = { ENABLE_IDE_INTEGRATION = "true", CLAUDE_CODE_SSE_PORT = tostring(server.port) },
    on_exit = function()
      vim.schedule(function() pcall(vim.api.nvim_buf_delete, buf, { force = true }) end)
    end,
  })
  extras[#extras + 1] = buf
  for _, key in ipairs({ "h", "j", "k", "l" }) do
    vim.keymap.set("t", "<C-" .. key .. ">", "<C-\\><C-n><C-w>" .. key, { buffer = buf })
  end
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.cmd("startinsert")
end

function M.follow_workspaces()
  local group = vim.api.nvim_create_augroup("claude_same_in_every_workspace", { clear = true })
  vim.api.nvim_create_autocmd("TabLeave", {
    group = group,
    callback = function() vim.g.claude_on = any_here() end,
  })
  vim.api.nvim_create_autocmd("TabEnter", {
    group = group,
    callback = function()
      vim.schedule(function()
        local missing = vim.iter(buffers()):any(function(b) return not window_here(b) end)
        if vim.g.claude_on and missing then
          if not any_here() then hide() end
          show()
        elseif not vim.g.claude_on and any_here() then
          hide()
        end
      end)
    end,
  })
end

return M
