-- VS Code Dark+ look (Mofiqul/vscode.nvim)
return {
  {
    "Mofiqul/vscode.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      italic_comments = true,
      underline_links = true,
      color_overrides = {
        d_black_10 = "#15191f",
        d_black_20 = "#191e25",
        d_black_30 = "#1b2028",
        d_black_40 = "#1d222a",
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "vscode" },
  },
}
