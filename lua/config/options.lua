-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Keep 10 lines visible ahead of and behind the cursor.
vim.opt.scrolloff = 10

-- No smooth-scroll animation: jumps land at once, so [ and ] can be pressed repeatedly.
vim.g.snacks_scroll = false

-- Only yanks reach the system clipboard (see autocmds.lua); d, x and c stay inside Neovim.
vim.opt.clipboard = ""

-- iTerm keeps Cmd+C for itself. While Neovim runs, the tab uses the "(nvim)" copy of its profile
-- (iTerm2/DynamicProfiles/nvim-cmd-c.json), which sends Cmd+C on to Neovim.
local profile = vim.env.ITERM_PROFILE
local profiles = vim.fn.expand("~/Library/Application Support/iTerm2/DynamicProfiles/nvim-cmd-c.json")
if profile and vim.uv.fs_stat(profiles) then
  local function use(name)
    vim.api.nvim_ui_send("\27]1337;SetProfile=" .. name .. "\7")
  end
  local group = vim.api.nvim_create_augroup("iterm_cmd_c", { clear = true })
  vim.api.nvim_create_autocmd("UIEnter", { group = group, callback = function() use(profile .. " (nvim)") end })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, { group = group, callback = function() use(profile) end })
  vim.api.nvim_create_autocmd("VimResume", { group = group, callback = function() use(profile .. " (nvim)") end })
end
