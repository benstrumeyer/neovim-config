-- Language servers for web and config files. Linting uses each project's own configs
-- (eslint.config.js, stylelint.config.js, .prettierrc, .editorconfig).
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Shift+K is "up 10 lines"; hover docs move to gh
        ["*"] = {
          keys = {
            { "K", false },
            { "gh", function() return vim.lsp.buf.hover() end, desc = "Hover docs" },
          },
        },
        bashls = {},        -- shell scripts; runs shellcheck on them
        cssls = {},         -- CSS modules
        stylelint_lsp = {   -- the project's Stylelint rules, inline
          filetypes = { "css" },
          settings = { stylelintplus = { autoFixOnFormat = false } },
        },
        eslint = {          -- run from the project root
          settings = { workingDirectory = { mode = "location" } },
        },
        html = {},
        terraformls = {},   -- .tf / .hcl (OpenTofu files)
      },
    },
  },
  {
    -- Never auto-format markdown files
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft.markdown = nil
      opts.formatters_by_ft["markdown.mdx"] = nil
    end,
  },
}
