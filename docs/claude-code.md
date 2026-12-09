# Claude Code in Neovim

Claude Code runs in a terminal pane next to your files. The plugin connects the pane to Neovim, so Claude
knows what you are looking at, the same way it does in VS Code.

## The "1 line selected" badge

Select some lines in Neovim (press `v` or `V` and move). The Claude Code prompt shows a badge such as
`[ 1 line selected ]`. That means Claude can see those lines. Ask a question like "what does this do?" and
Claude answers about exactly that selection, without you pasting anything.

- `Space a s` in visual mode sends the selection with its file name and line numbers.
- `Space a b` sends the whole current file.
- In the file tree, `Space a s` on a file sends it.
- Without selecting anything, Claude still knows which file you have open.

## Starting it

1. Open Neovim in a project folder: `cd my-project` then `nvim`.
2. Claude opens by itself on the right when Neovim starts with no file argument.
   Press `Space c` to hide or show it.
3. `Space a n` adds a second Claude pane below, for a second conversation.

## Changes Claude proposes

When Claude wants to edit a file, Neovim opens a diff. `Space a a` accepts it, `Space a d` denies it.

## How it works

The plugin starts a small WebSocket server inside Neovim and writes a lock file in `~/.claude/ide/`.
When `claude` starts in a pane opened by Neovim, it finds that file and connects. Neovim then sends it the
open file, the selection and the diagnostics. Details are in `vendor/claudecode.nvim/PROTOCOL.md` and
`vendor/claudecode.nvim/ARCHITECTURE.md`.

## Changing the plugin

The plugin lives in `vendor/claudecode.nvim/`, as a plain copy of
[coder/claudecode.nvim](https://github.com/coder/claudecode.nvim). Edit the Lua files there and restart
Neovim. `vendor/claudecode.nvim/UPSTREAM.md` says which upstream commit it came from. The key bindings
and the extra panes are in `lua/plugins/claudecode.lua` and `lua/config/claude_panes.lua`.

## If it does not connect

- Run `:checkhealth claudecode`.
- Make sure `claude` runs in a normal terminal. If it is installed somewhere Neovim cannot find it, set
  `terminal_cmd = "/full/path/to/claude"` in the `opts` of `lua/plugins/claudecode.lua`.
- Start `claude` from the Neovim pane (`Space c`), not from a separate terminal window.
