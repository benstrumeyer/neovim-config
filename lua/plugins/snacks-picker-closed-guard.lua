-- snacks.nvim schedules a layout refresh on VimResized; if the picker closes before it runs,
-- set_layout indexes the cleared `preview` field and errors. Skip the refresh once closed.
return {
  "folke/snacks.nvim",
  opts = function(_, opts)
    local Picker = require("snacks.picker.core.picker")
    if not Picker._closed_guard then
      Picker._closed_guard = true
      local set_layout = Picker.set_layout
      Picker.set_layout = function(self, ...)
        if self.closed or not self.preview then
          return
        end
        return set_layout(self, ...)
      end
    end
    return opts
  end,
}
