# Install on macOS

## 1. Install the tools

You need [Homebrew](https://brew.sh). Then:

```sh
brew install neovim git ripgrep fd node
brew install --cask font-jetbrains-mono-nerd-font
xcode-select --install
```

- Neovim must be **0.11.2 or newer**. Check with `nvim --version`.
- `xcode-select --install` gives you the C compiler that Treesitter (syntax colors) needs. Skip it if
  `cc --version` already works.
- Optional: `brew install lazygit`.

## 2. Pick the Nerd Font in your terminal

Icons in the file tree are drawn by a Nerd Font. Open your terminal's settings and choose
**JetBrainsMono Nerd Font** (iTerm2: Settings > Profiles > Text > Font).

## 3. Let Option act as Alt

Several shortcuts use Alt (Alt+Left, Alt+Right, Alt+h/j/k/l, Alt+Down). On a Mac, the Option key
only works as Alt if the terminal is told to.

- iTerm2: Settings > Profiles > Keys > General > set **Left Option key** to **Esc+**.
- Terminal.app: Settings > Profiles > Keyboard > tick **Use Option as Meta key**.
- Ghostty: `macos-option-as-alt = true` in its config.
- Kitty: `macos_option_as_alt yes` in `kitty.conf`.

## 4. Get the config

If you already have a Neovim config, move it out of the way first:

```sh
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim ~/.cache/nvim.bak
```

Then clone this repo as your config and start Neovim:

```sh
git clone https://github.com/<your-github-name>/neovim-config ~/.config/nvim
nvim
```

The first start installs every plugin. Wait for it to finish, then quit with `:q` and start `nvim` again.
Run `:checkhealth` if something looks wrong.

## 5. Install Claude Code

The `Space c` shortcut starts the `claude` command, so it has to be installed:

```sh
curl -fsSL https://claude.ai/install.sh | bash
```

Run `claude` once in a normal terminal to sign in. Then open Neovim in a project folder
(`cd my-project && nvim`) and press `Space c`.

## Optional: iTerm2 font profile

If you keep a separate iTerm2 profile with the Nerd Font, set `vim.g.iterm_font_profile = "Your Profile Name"`
at the top of `init.lua`. Neovim then switches to that profile while it runs and back when it quits.
