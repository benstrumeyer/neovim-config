-- Claude Code inside Neovim: Claude sees the current file and selection.
-- This is our own copy of coder/claudecode.nvim (see vendor/claudecode.nvim/UPSTREAM.md); edit it freely.
return {
  {
    -- Run Codelens sits on Space c c, one key past the Claude toggle, so it is turned off.
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = { keys = { { "<leader>cc", false, mode = { "n", "x" } }, { "<leader>cC", false } } },
      },
    },
  },
  {
  dir = vim.fn.stdpath("config") .. "/vendor/claudecode.nvim",
  name = "claudecode.nvim",
  init = function()
    require("config.claude_panes").follow_workspaces()
    -- Space c toggles Claude. Buffer-local with nowait so it fires at once
    -- instead of waiting for the longer Space c... code shortcuts.
    local function map(buf)
      if not vim.api.nvim_buf_is_valid(buf) then return end
      vim.keymap.set({ "n", "x" }, "<leader>c", function() require("config.claude_panes").toggle() end,
        { buffer = buf, nowait = true, desc = "Show/hide Claude" })
    end
    vim.api.nvim_create_autocmd({ "BufEnter", "FileType", "LspAttach" }, {
      group = vim.api.nvim_create_augroup("claude_space_c", { clear = true }),
      callback = function(a) vim.schedule(function() map(a.buf) end) end,
    })
  end,
  dependencies = { "folke/snacks.nvim" },
  config = true,
  keys = {
    { "<leader>a", nil, desc = "AI/Claude Code" },
    { "<leader>ac", function() require("config.claude_panes").toggle() end, desc = "Show/hide Claude" },
    { "<leader>an", function() require("config.claude_panes").new() end, desc = "New Claude split" },
    { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
    { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
    { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
    { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send selection to Claude" },
    { "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>", desc = "Add file", ft = { "neo-tree" } },
    { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
    { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
  },
  },
}
