# What each file does

```
init.lua                      starts lazy.nvim and the workspace behaviour
lazy-lock.json                the exact plugin versions (keep it committed)
lazyvim.json                  LazyVim's own settings
.neoconf.json                 Lua language-server settings for editing this config
stylua.toml                   formatting rules for the Lua files
lua/config/
  lazy.lua                    installs lazy.nvim and lists LazyVim and its extras
  options.lua                 editor options (scroll margin, clipboard)
  keymaps.lua                 all the custom shortcuts (see docs/hotkeys.md)
  autocmds.lua                save on Esc, clipboard sync, no spell-check in markdown
  workspace.lua               restores the last session; opens the tree and Claude on start
  claude_panes.lua            extra Claude panes and "same panes in every workspace"
lua/plugins/
  claudecode.lua              Claude Code plugin and its Space a keys
  colorscheme.lua             VS Code Dark+ colors
  neo-tree.lua                the file tree and how it behaves
  harpoon.lua                 per-workspace marks (Space m / x / j / k)
  scope.lua                   each workspace has its own open files
  session.lua                 remembers your open files between runs
  git.lua                     Neogit and Diffview
  editing.lua                 surround, move lines, outline, debugger, multiple cursors, pretty markdown
  copy-history.lua            copy history (Space v)
  project-lsp.lua             language servers for web and config files
  icons.lua                   file icons
  which-key.lua               tidies the Space help menu
  save-key.lua                frees Space s for saving
  snacks-picker-closed-guard.lua   works around a picker error on window resize
vendor/claudecode.nvim/       the Claude Code plugin (see its UPSTREAM.md)
docs/                         these guides
```

## Where to change things

- A shortcut: `lua/config/keymaps.lua`, or the `keys = { ... }` list in the plugin's file.
- An editor option: `lua/config/options.lua`.
- Add a plugin: create a new file in `lua/plugins/` that returns a plugin spec. lazy.nvim loads it.
- Add a LazyVim extra: add an `{ import = "lazyvim.plugins.extras..." }` line in `lua/config/lazy.lua`.
