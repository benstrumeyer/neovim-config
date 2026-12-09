-- Space s saves, so drop the symbol keys LazyVim adds under it when a language server attaches.
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      ["*"] = {
        keys = {
          { "<leader>ss", false },
          { "<leader>sS", false },
        },
      },
    },
  },
}
