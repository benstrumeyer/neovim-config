-- Sidebar file tree. It is a normal buffer: "/" is Vim's own search over the
-- visible lines (n / N for next / previous), and counts like 41j work.
-- Open/closed is shared: open or close it in one workspace and every
-- workspace follows.

local function tree_in_this_tab()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "neo-tree" then return true end
  end
  return false
end

local function remember(state)
  return function()
    if not vim.g.tree_syncing then vim.g.tree_on = state end
  end
end

return {
  "nvim-neo-tree/neo-tree.nvim",
  init = function()
    local ns = vim.api.nvim_create_namespace("tree_selected_name")
    local function colors()
      vim.api.nvim_set_hl(0, "NeoTreeCursorLine", {})
      vim.api.nvim_set_hl(0, "TreeSelectedName", { bg = "#264f9e", bold = true })
    end
    local function mark_name(buf)
      if vim.bo[buf].filetype ~= "neo-tree" or buf ~= vim.api.nvim_get_current_buf() then return end
      vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
      local row = vim.api.nvim_win_get_cursor(0)[1] - 1
      local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
      local start = vim.fn.match(line, "[^ │└├─]")
      if start < 0 then return end
      vim.api.nvim_buf_set_extmark(buf, ns, row, start, { end_col = #line, hl_group = "TreeSelectedName", priority = 200 })
    end
    colors()
    local group = vim.api.nvim_create_augroup("tree_selected_name", { clear = true })
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = colors })
    vim.api.nvim_create_autocmd({ "CursorMoved", "BufEnter", "TextChanged" }, {
      group = group,
      callback = function(ev) mark_name(ev.buf) end,
    })
    -- Preview is on by default: resting on a file in the tree shows it in the editor pane
    vim.api.nvim_create_autocmd("CursorMoved", {
      group = vim.api.nvim_create_augroup("tree_preview_by_default", { clear = true }),
      callback = function(ev)
        if vim.bo[ev.buf].filetype ~= "neo-tree" then return end
        local preview = require("neo-tree.sources.common.preview")
        if preview.is_active() then return end
        local state = require("neo-tree.sources.manager").get_state("filesystem")
        if not state.tree or state.winid ~= vim.api.nvim_get_current_win() then return end
        local node = state.tree:get_node()
        if not node or node.type ~= "file" then return end
        state.config = { use_float = false }
        pcall(preview.toggle, state)
      end,
    })
    vim.api.nvim_create_autocmd("TabEnter", {
      group = vim.api.nvim_create_augroup("tree_same_in_every_workspace", { clear = true }),
      callback = function()
        vim.schedule(function()
          local want = vim.g.tree_on == true
          if want == tree_in_this_tab() then return end
          vim.g.tree_syncing = true
          pcall(vim.cmd, want and "Neotree show" or "Neotree close")
          vim.g.tree_syncing = false
        end)
      end,
    })
  end,
  opts = {
    filesystem = {
      -- Moving the tree's root never changes Neovim's working folder
      bind_to_cwd = false,
      window = {
        mappings = {
          ["<bs>"] = "none", -- Backspace no longer climbs to the parent folder
        },
      },
      follow_current_file = { enabled = true },
      filtered_items = { visible = true, hide_dotfiles = false, hide_gitignored = true },
    },
    window = {
      mappings = {
        ["<cr>"] = {                        -- open the file but stay in the tree, so several can be opened in a row
          function(state)
            local node = state.tree:get_node()
            if require("neo-tree.utils").is_expandable(node) then
              state.commands["toggle_node"](state)
            else
              local tree_win = state.winid
              state.commands["open"](state)
              if vim.api.nvim_win_is_valid(tree_win) then vim.api.nvim_set_current_win(tree_win) end
            end
          end,
          desc = "open, stay in tree",
        },
        ["<s-cr>"] = "open",                -- open the file and go into it
        ["/"] = "none",                     -- give "/" back to Vim search
        ["z"] = "none",                     -- give z back to Vim, so zz / zt / zb scroll instead of collapsing every folder
        ["Z"] = "close_all_nodes",          -- collapse every folder
        ["F"] = "fuzzy_finder",             -- fuzzy find files anywhere in the tree
        ["D"] = "fuzzy_finder_directory",   -- fuzzy find folders anywhere in the tree
      },
    },
    event_handlers = {
      {
        event = "neo_tree_buffer_enter",
        handler = function()
          vim.opt_local.number = true
          vim.opt_local.relativenumber = true
          vim.opt_local.statuscolumn = "%#LineNr#%=%{v:relnum?v:relnum:v:lnum}  "
        end,
      },
      { event = "neo_tree_window_after_open", handler = remember(true) },
      { event = "neo_tree_window_after_close", handler = remember(false) },
    },
  },
}
