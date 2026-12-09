-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Keep 10 lines visible ahead of and behind the cursor.
vim.opt.scrolloff = 10

-- No smooth-scroll animation: jumps land at once, so [ and ] can be pressed repeatedly.
vim.g.snacks_scroll = false

-- Only yanks reach the system clipboard (see autocmds.lua); d, x and c stay inside Neovim.
vim.opt.clipboard = ""
