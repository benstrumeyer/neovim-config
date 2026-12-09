-- Editing and code-reading helpers.
return {
  -- gsa / gsd / gsr: add, delete, replace surrounding quotes, brackets, tags
  -- (gsaiw" wraps a word in quotes, gsd" removes quotes, gsr"' swaps " for ')
  { "nvim-mini/mini.surround", version = false, opts = {} },

  -- Alt + h/j/k/l moves the current line or selection
  { "nvim-mini/mini.move", version = false, opts = {} },

  -- Keeps the name of the method/class you are inside pinned at the top
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "VeryLazy",
    opts = { max_lines = 3, multiline_threshold = 1 },
  },

  -- Outline of the file: Space o toggles it
  {
    "stevearc/aerial.nvim",
    cmd = { "AerialToggle", "AerialOpen" },
    keys = { { "<leader>o", "<cmd>AerialToggle! right<cr>", desc = "File outline" } },
    opts = { layout = { min_width = 30 }, attach_mode = "global", show_guides = true },
  },

  -- Debugger UI, with F-keys like VS Code. Add adapters for your language in config below.
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
    },
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: start / continue" },
      { "<F6>", function() require("dap").terminate() end, desc = "Debug: stop" },
      { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
      { "<S-F11>", function() require("dap").step_out() end, desc = "Debug: step out" },
      { "<leader>u", function() require("dapui").toggle() end, desc = "Debug: show/hide panels" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      require("nvim-dap-virtual-text").setup()
      dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui"] = function() dapui.close() end
    end,
  },

  -- Multiple cursors, like VS Code. Ctrl-n starts, Alt-Down / Alt-Up add a cursor down / up.
  {
    "mg979/vim-visual-multi",
    branch = "master",
    event = "VeryLazy",
    init = function()
      vim.g.VM_default_mappings = 1
      vim.g.VM_maps = {
        ["Add Cursor Down"] = "<M-Down>",
        ["Add Cursor Up"] = "<M-Up>",
      }
      vim.g.VM_theme = "iceblue"
    end,
  },

  -- Draws markdown nicely inside the editor (headings, tables, code blocks, checkboxes)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    keys = { { "<leader>y", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle pretty markdown" } },
    opts = { code = { sign = false, width = "block", right_pad = 1 }, heading = { sign = false } },
  },
}
