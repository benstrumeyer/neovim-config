-- Marks per workspace: each workspace (tab page) keeps its own harpoon list,
-- saved per project folder and workspace number.
local function ws_key()
  return vim.uv.cwd() .. "::workspace" .. vim.fn.tabpagenr()
end

return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    local harpoon = require("harpoon")
    harpoon:setup({
      settings = { key = ws_key, save_on_toggle = true, sync_on_ui_close = true },
    })
    -- In the marks list: press 1-9 to jump straight to that mark
    harpoon:extend({
      UI_CREATE = function(cx)
        for i = 1, 9 do
          vim.keymap.set("n", tostring(i), function()
            if i <= vim.api.nvim_buf_line_count(cx.bufnr) then
              vim.api.nvim_win_set_cursor(0, { i, 0 })
              harpoon.ui:select_menu_item()
            end
          end, { buffer = cx.bufnr, desc = "Go to mark " .. i })
        end
        -- In the editable marks list (Space X): Space X closes it again, and v / V / Ctrl+v do nothing,
        -- so a stray v never starts highlighting lines.
        vim.keymap.set("n", "<leader>X", function() harpoon.ui:close_menu() end,
          { buffer = cx.bufnr, nowait = true, desc = "Close marks" })
        for _, key in ipairs({ "v", "V", "<C-v>" }) do
          vim.keymap.set("n", key, "<Nop>", { buffer = cx.bufnr })
        end
      end,
    })
  end,
  keys = {
    { "<leader>m", function()
        local list = require("harpoon"):list()
        local item = list.config.create_list_item(list.config)
        local marked = item and list:get_by_value(item.value)
        if marked then
          list:remove(marked)
          vim.notify("Unmarked in workspace " .. vim.fn.tabpagenr())
        else
          list:add(item)
          vim.notify("Marked in workspace " .. vim.fn.tabpagenr())
        end
      end, desc = "Mark / unmark file (this workspace)" },
    { "<leader>x", function()
        local list = require("harpoon"):list()
        Snacks.picker.pick({
          title = "Marks (workspace " .. vim.fn.tabpagenr() .. ")",
          finder = function()
            local items = {}
            for i = 1, list:length() do
              local mark = list:get(i)
              if mark and mark.value ~= "" then
                local ctx = mark.context or {}
                items[#items + 1] = {
                  idx = i,
                  text = mark.value,
                  file = mark.value,
                  pos = { ctx.row or 1, ctx.col or 0 },
                }
              end
            end
            return items
          end,
          format = function(item, picker)
            local line = { { item.idx .. "  ", "SnacksPickerIdx" } }
            vim.list_extend(line, Snacks.picker.format.file(item, picker))
            return line
          end,
          preview = "file",
          sort = { fields = { "idx" } },
          matcher = { sort_empty = false },
          confirm = function(picker, item)
            picker:close()
            if item then list:select(item.idx) end
          end,
          actions = {
            remove_mark = function(picker, item)
              if not item then return end
              list:remove_at(item.idx)
              picker:find()
            end,
          },
          win = {
            input = { keys = { ["<c-x>"] = { "remove_mark", mode = { "n", "i" } } } },
            list = { keys = { ["dd"] = "remove_mark" } },
          },
        })
      end, desc = "Show marks (this workspace)" },
    { "<leader>X", function()
        local h = require("harpoon"); h.ui:toggle_quick_menu(h:list())
      end, desc = "Edit marks list (this workspace)" },
    { "<leader>j", function() require("harpoon"):list():next() end, desc = "Next mark" },
    { "<leader>k", function() require("harpoon"):list():prev() end, desc = "Previous mark" },
    { "<F3>", function() require("harpoon"):list():prev() end, desc = "Previous mark (this workspace)" },
    { "<F4>", function() require("harpoon"):list():next() end, desc = "Next mark (this workspace)" },
  },
}
