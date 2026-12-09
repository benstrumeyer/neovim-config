-- Copy history (yanky): every copy is remembered. Space v opens the list of past copies.
-- LazyVim's Space x group (errors, quickfix, location list, todos) is removed so that
-- Space x can open the marks list straight away.
return {
  {
    "gbprod/yanky.nvim",
    keys = {
      { "<leader>p", false },
      {
        "<leader>v",
        function()
          Snacks.picker.yanky({
            win = {
              -- dd deletes an entry; V, move, then d deletes several.
              list = { keys = { ["dd"] = "delete", ["d"] = { "delete_lines", mode = "x" } } },
              input = { keys = { ["dd"] = "delete" } },
            },
            actions = {
              delete_lines = function(picker)
                local from, to = vim.fn.line("v"), vim.fn.line(".")
                vim.cmd("normal! \27")
                local items = {}
                for row = math.min(from, to), math.max(from, to) do
                  items[#items + 1] = picker.list:get(picker.list:row2idx(row))
                end
                picker.list:set_selected(items)
                picker:action("delete")
              end,
              -- Enter copies the entry (register and system clipboard) without pasting it.
              confirm = function(picker)
                local selected = picker:selected({ fallback = true })
                picker:close()
                if #selected == 0 then return end
                local text, regtype = selected[1].regcontents, selected[1].regtype
                if #selected > 1 then
                  text = table.concat(vim.tbl_map(function(i) return (i.regcontents:gsub("\n$", "")) end, selected), "\n")
                  regtype = "V"
                end
                vim.fn.setreg("+", text, regtype)
                vim.fn.setreg('"', text, regtype)
                vim.notify("Copied")
              end,
            },
          })
        end,
        mode = { "n", "x" },
        desc = "Copy history",
      },
    },
  },
  {
    "folke/trouble.nvim",
    keys = {
      { "<leader>xx", false },
      { "<leader>xX", false },
      { "<leader>xL", false },
      { "<leader>xQ", false },
    },
  },
  {
    "folke/todo-comments.nvim",
    keys = {
      { "<leader>xt", false },
      { "<leader>xT", false },
    },
  },
}
