local group = vim.api.nvim_create_augroup("workspace_session", { clear = true })
local restored = false

local function is_tool(win)
  local buf = vim.api.nvim_win_get_buf(win)
  return vim.bo[buf].buftype == "terminal" or vim.bo[buf].filetype == "neo-tree"
end

local function close_tool_windows()
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local tools, others = {}, 0
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
      if vim.api.nvim_win_get_config(win).relative == "" then
        if is_tool(win) then
          table.insert(tools, win)
        else
          others = others + 1
        end
      end
    end
    if #tools > 0 and others == 0 then
      vim.api.nvim_open_win(vim.api.nvim_create_buf(true, false), false, { split = "right", win = tools[1] })
    end
    for _, win in ipairs(tools) do
      pcall(vim.api.nvim_win_close, win, true)
    end
  end
end

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "PersistenceSavePre",
  callback = function()
    close_tool_windows()
    pcall(vim.cmd, "ScopeSaveState")
  end,
})

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "PersistenceLoadPost",
  callback = function()
    restored = true
    pcall(vim.cmd, "ScopeLoadState")
  end,
})

vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  nested = true,
  callback = function()
    if vim.fn.argc() > 0 then return end
    vim.defer_fn(function()
      if not restored then require("persistence").load() end
      if #vim.api.nvim_list_uis() == 0 then return end
      if vim.env.TERM_PROGRAM == "iTerm.app" and vim.g.iterm_font_profile then
        vim.api.nvim_ui_send("\27]1337;SetProfile=" .. vim.g.iterm_font_profile .. "\7")
        vim.api.nvim_create_autocmd("VimLeavePre", {
          group = group,
          callback = function()
            pcall(vim.api.nvim_ui_send, "\27]1337;SetProfile=Default\7")
          end,
        })
      end
      vim.cmd("Neotree show")
      require("lazy").load({ plugins = { "claudecode.nvim" } })
      require("claudecode.terminal").ensure_visible()
    end, 100)
  end,
})
