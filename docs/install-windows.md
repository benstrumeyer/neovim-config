# Install on Windows 10 / 11

All commands below run in **PowerShell**. Use Windows Terminal (it comes with Windows 11; on Windows 10
install it from the Microsoft Store).

## 1. Install the tools

```powershell
winget install Neovim.Neovim
winget install Git.Git
winget install BurntSushi.ripgrep.MSVC
winget install sharkdp.fd
winget install OpenJS.NodeJS.LTS
winget install zig.zig
```

- Neovim must be **0.11.2 or newer**. Close and reopen PowerShell, then check with `nvim --version`.
- `zig` is used as the C compiler that Treesitter (syntax colors) needs. Any other C compiler works too
  (Visual Studio Build Tools, or MinGW).
- Optional: `winget install JesseDuffield.lazygit`.

## 2. Install a Nerd Font

Download **JetBrainsMono Nerd Font** from <https://www.nerdfonts.com/font-downloads>, unzip it, select
all the `.ttf` files, right-click, and choose **Install**. Then in Windows Terminal open
Settings > Defaults (or your profile) > Appearance > Font face, and choose **JetBrainsMono Nerd Font**.

## 3. Get the config

If you already have a Neovim config, move it out of the way first:

```powershell
Rename-Item $env:LOCALAPPDATA\nvim nvim.bak
Rename-Item $env:LOCALAPPDATA\nvim-data nvim-data.bak
```

Then clone this repo as your config and start Neovim:

```powershell
git clone https://github.com/<your-github-name>/neovim-config $env:LOCALAPPDATA\nvim
nvim
```

The first start installs every plugin. Wait for it to finish, then quit with `:q` and start `nvim` again.
Run `:checkhealth` if something looks wrong.

## 4. Install Claude Code

The `Space c` shortcut starts the `claude` command, so it has to be installed:

```powershell
irm https://claude.ai/install.ps1 | iex
```

Run `claude` once in PowerShell to sign in. Then open Neovim in a project folder
(`cd my-project; nvim`) and press `Space c`.

## 5. Windows hotkeys

Neovim receives the same keys on Windows and on a Mac. The difference is the modifier names:

| On a Mac | On Windows |
|---|---|
| Option (Alt) | Alt |
| Ctrl | Ctrl |
| Cmd | not used by this config |

So `Alt+Left` on Windows is the same shortcut as `Option+Left` on a Mac. The full list is in
[hotkeys.md](hotkeys.md).

Windows Terminal grabs a few of these keys for itself before Neovim sees them. If one does nothing, it is
probably this. Open Windows Terminal Settings > **Open JSON file** and add these entries to the `actions` list:

```json
{ "command": "unbound", "keys": "alt+left" },
{ "command": "unbound", "keys": "alt+right" },
{ "command": "unbound", "keys": "alt+up" },
{ "command": "unbound", "keys": "alt+down" },
{ "command": "unbound", "keys": "ctrl+tab" },
{ "command": "unbound", "keys": "ctrl+shift+tab" }
```

That frees Alt+arrows (go back / forward, add a cursor) and Ctrl+Tab (next tab). Windows Terminal then no
longer uses them to move between its own panes and tabs. You can also skip this step: every one of these
actions has a second shortcut that always works (see the "Works everywhere" notes in [hotkeys.md](hotkeys.md)).

## Optional: clipboard

Copying with `y` and pasting from other apps works out of the box. If it is slow, install
`winget install equalsraf.win32yank` and Neovim will use it automatically.
