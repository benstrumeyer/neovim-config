# neovim-config

A [LazyVim](https://www.lazyvim.org/) setup with a VS Code feel, a file tree, workspaces (tabs),
harpoon marks, git tools, and **Claude Code built into the editor**. It works on macOS and Windows.

Claude Code sees the file you have open and the lines you select. That is the little
`[ 1 line selected ]` badge you see in the Claude Code prompt: Neovim tells Claude which lines are
highlighted, and Claude uses them as context. See [docs/claude-code.md](docs/claude-code.md).

The Claude Code plugin ([coder/claudecode.nvim](https://github.com/coder/claudecode.nvim), MIT) is
copied into this repo under `vendor/claudecode.nvim`, so it can be edited with the rest of the config.

## Install

| Your computer | Guide |
|---|---|
| macOS | [docs/install-mac.md](docs/install-mac.md) |
| Windows 10/11 | [docs/install-windows.md](docs/install-windows.md) |

The short version: install Neovim 0.11.2 or newer, Git, ripgrep, a Nerd Font and a C compiler, put this
repo in your Neovim config folder, and start `nvim`. The first start downloads every plugin by itself.

## Learn the keys

[docs/hotkeys.md](docs/hotkeys.md) lists every shortcut, with a Mac column and a Windows column.
Inside Neovim, press `Space` and wait a moment: a menu shows what each key does.

The most useful ones to start with (`Space` is the leader key):

| Keys | What it does |
|---|---|
| `Space e` | Jump into the file tree, and back out again |
| `Space f` | Find a file by name |
| `Space s` | Save |
| `Space w` | Save and close the file |
| `Space c` | Show or hide Claude |
| `Space 1` ... `Space 9` | Switch workspace |
| `Space m` / `Space x` | Mark a file / list marked files |

## What is in here

See [docs/files.md](docs/files.md) for a map of every file. In short:

- `init.lua` and `lua/config/` hold options, keymaps, autocommands and the workspace behaviour.
- `lua/plugins/` holds one file per plugin or feature.
- `vendor/claudecode.nvim/` is the Claude Code plugin.
- `lazy-lock.json` pins every plugin version, so everyone gets the same setup.

## Updating

Inside Neovim: `:Lazy sync` updates plugins. Commit the changed `lazy-lock.json` to keep versions pinned.

## License

Apache 2.0 for the config (see `LICENSE`). The vendored plugin keeps its own MIT license in
`vendor/claudecode.nvim/LICENSE`.
