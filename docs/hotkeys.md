# Hotkeys

`Space` is the leader key. "Space e" means: press Space, let go, press e.
Press `Space` in Neovim and wait a moment to see a menu of what is available.

The keys are the same on Mac and Windows. Only the modifier names differ:

| Mac | Windows |
|---|---|
| Option | Alt |
| Ctrl | Ctrl |
| Shift | Shift |
| Fn + F-key (laptops) | F-key (or Fn + F-key on laptops) |

On a Mac, Option only works as Alt after a terminal setting; see [install-mac.md](install-mac.md).
On Windows, Windows Terminal takes a few Alt/Ctrl keys for itself; see [install-windows.md](install-windows.md).
Every key that can be taken has a second way that always works, listed as "Works everywhere".

## Files and tabs

| Keys | What it does |
|---|---|
| `Space e` | Move into the file tree; press again to go back to your file |
| `Space f` | Find a file by name |
| `Space s` | Save the file |
| `Space w` | Save and close the file |
| `Ctrl+w` | Close the file (asks if unsaved) |
| `Space z` | List open files |
| `Space i` | Reopen the file you closed last (press again for the one before) |
| `Space r` / `Space t` | Previous / next tab, stopping at the ends |
| `Shift+h` / `Shift+l` | Previous / next tab |
| `Tab` / `q` | Previous / next tab |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | Next / previous tab. Works everywhere: `Space t` / `Space r` |
| `Space d` | Split the window to the right |
| `Space h` | Split the window downward |
| `Ctrl+h`, `Ctrl+j`, `Ctrl+k`, `Ctrl+l` | Move between windows |

Leaving insert mode (`Esc`) saves the file automatically.

## Moving around

| Keys | What it does |
|---|---|
| `Shift+j` or `-` | Down 10 lines |
| `Shift+k` or `=` | Up 10 lines |
| `[` / `]` | Jump to the next / previous blank line |
| `Alt+Left` / `Alt+Right` | Go back / forward to where you were. Works everywhere: `r` / `t` |
| `F12` | Go to definition |
| `Shift+F12` (or `F24`) | Find references |
| `F2` | Rename the symbol under the cursor |
| `gh` | Hover documentation |
| `Space o` | File outline (functions and classes) |

## Workspaces

A workspace is a Neovim tab page. Each one has its own open files and its own marks.

| Keys | What it does |
|---|---|
| `Space 1` ... `Space 9`, `Space 0` | Go to workspace 1 to 10 (created if missing) |
| `Space [` / `Space ]` | Previous / next workspace |
| `Space ,` | Close this workspace |

## Marks (harpoon)

| Keys | What it does |
|---|---|
| `Space m` | Mark or unmark this file |
| `Space x` | List marks (`dd` or `Ctrl+x` removes one) |
| `Space X` | Edit the marks list as text |
| `Space j` / `Space k` | Next / previous mark |
| `F3` / `F4` | Previous / next mark |

## Editing

| Keys | What it does |
|---|---|
| `Alt+h`, `Alt+j`, `Alt+k`, `Alt+l` | Move the line or selection |
| `Ctrl+n` | Start multiple cursors on the word; press again for the next match |
| `Alt+Down` / `Alt+Up` | Add a cursor below / above |
| `gsa` | Add a surround, for example `gsaiw"` wraps a word in quotes |
| `gsd` | Delete a surround, for example `gsd"` |
| `gsr` | Replace a surround, for example `gsr"'` |
| `Space v` | Copy history: every copy is remembered, Enter copies one again |
| `Space y` | Switch pretty markdown on or off |

Copies made with `y` go to the system clipboard. Deletes (`d`, `x`, `c`) stay inside Neovim.

## Git

| Keys | What it does |
|---|---|
| `Space g g` | Open Neogit (stage, commit, push) |
| `Space g v` | Diff view of all changes |
| `Space g H` | History of this file |
| `Space g A` | History of the whole repo |
| `Space g q` | Close the diff view |

## Debugging

| Keys | What it does |
|---|---|
| `F5` | Start or continue |
| `F6` | Stop |
| `F9` | Toggle a breakpoint |
| `F10` / `F11` | Step over / into |
| `Shift+F11` | Step out |
| `Space u` | Show or hide the debug panels |

The debugger needs an adapter for your language. Add one in `lua/plugins/editing.lua`.

## Claude Code

| Keys | What it does |
|---|---|
| `Space c` | Show or hide Claude |
| `Space a c` | Show or hide every Claude pane |
| `Space a n` | Open another Claude pane below |
| `Space a f` | Focus the Claude pane |
| `Space a r` | Resume an earlier Claude conversation |
| `Space a b` | Send the current file to Claude as context |
| `Space a s` | In visual mode: send the selected lines to Claude. In the file tree: send the file |
| `Space a a` / `Space a d` | Accept / deny a change Claude proposes |

More in [claude-code.md](claude-code.md).

## File tree

| Keys | What it does |
|---|---|
| `Enter` | Open the file but stay in the tree (folders expand) |
| `Shift+Enter` | Open the file and go into it |
| `/` | Search the visible lines |
| `F` / `D` | Fuzzy find a file / a folder anywhere in the tree |
| `Z` | Collapse every folder |
| `a` | Add a file (end the name with `/` for a folder) |
| `d` / `r` / `m` | Delete / rename / move |
| `y` / `x` / `p` | Copy / cut / paste |
