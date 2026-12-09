-- Remove LazyVim's help-menu groups for keys we use directly (Space d, f, w),
-- so the menu shows our descriptions instead of empty groups.
return {
  "folke/which-key.nvim",
  opts = function(_, opts)
    local drop = { ["<leader>d"] = true, ["<leader>f"] = true, ["<leader>s"] = true,["<leader>w"] = true }
    local function clean(t)
      for i = #t, 1, -1 do
        local v = t[i]
        if type(v) == "table" then
          if type(v[1]) == "string" and drop[v[1]] and (v.group or v.proxy) then
            table.remove(t, i)
          else
            clean(v)
          end
        end
      end
    end
    clean(opts.spec or {})
  end,
}
