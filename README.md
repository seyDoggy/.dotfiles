# dotfiles

Lightweight, cross-platform dotfiles for macOS, Ubuntu, WSL2, and remote Linux servers.

## What's included

- `.vimrc` — zero-plugin portable Vim config (`<Space>` leader)
- `.tmux.conf` — mouse, truecolor, OSC 52 clipboard, vi copy mode
- `.inputrc` — case-insensitive Readline/Bash completion
- `.config/nvim/init.lua` — shared terminal Neovim + `vscode-neovim` config (`lazy.nvim`)
- `.config/starship.toml` — two-line Powerline pill prompt
- `install.sh` — POSIX symlink installer with automatic backups (no package managers or `sudo`)

## Local install

```sh
git clone https://github.com/seyDoggy/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

Existing non-symlink files at target locations are moved to `~/.dotfiles_backup_<YYYYMMDD_HHMMSS>` before symlinking. Re-running `./install.sh` is safe and skips links that already point to this repo.

## Testing Neovim safely (`NVIM_APPNAME`)

To try the Neovim config without replacing your current `~/.config/nvim`:

```sh
ln -s ~/.dotfiles/.config/nvim ~/.config/nvim-test
NVIM_APPNAME=nvim-test nvim
```

Remove `~/.config/nvim-test` (and optionally `~/.local/share/nvim-test`) when done.

## Remote server drop-ins (AWS / Hostinger)

Download standalone configs directly without cloning the repo:

```sh
curl -fsSL https://raw.githubusercontent.com/seyDoggy/.dotfiles/main/.vimrc -o ~/.vimrc
curl -fsSL https://raw.githubusercontent.com/seyDoggy/.dotfiles/main/.tmux.conf -o ~/.tmux.conf
curl -fsSL https://raw.githubusercontent.com/seyDoggy/.dotfiles/main/.inputrc -o ~/.inputrc
```

## Shell snippets

### Zsh (case-insensitive completion + Starship)

```zsh
autoload -Uz compinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
compinit

command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
```

### Bash (Starship)

```bash
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"
```

### Optional guarded `PATH` / env lines

Add only what you use to your local `~/.bashrc` or `~/.zshrc`:

```sh
[ -d "$HOME/.local/bin" ] && PATH="$HOME/.local/bin:$PATH"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
[ -d "$HOME/Android/Sdk/platform-tools" ] && PATH="$HOME/Android/Sdk/platform-tools:$PATH"
```

## Terminal font

Install one Nerd Font in your terminal emulator (for example, **JetBrainsMono Nerd Font**) so Starship's rounded pill cap, powerline arrows, and git branch icon render properly.

## VS Code (`vscode-neovim`)

Minimal `settings.json` snippet:

```json
{
  "vscode-neovim.neovimExecutablePaths.linux": "/usr/bin/nvim",
  "vscode-neovim.neovimInitVimPaths.linux": "~/.config/nvim/init.lua"
}
```

On Windows 11 with WSL2, add:

```json
{
  "vscode-neovim.useWSL": true,
  "vscode-neovim.neovimExecutablePaths.linux": "/usr/bin/nvim"
}
```

Inside VS Code, `init.lua` skips all UI/picker/git plugins and loads only `kylechui/nvim-surround` (once `lazy.nvim` has been bootstrapped in terminal Neovim).
