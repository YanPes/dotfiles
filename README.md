# YanPes Dotfiles

**My personal development environment configs**: the shell, prompt, editor and multiplexer settings I use to bootstrap a Linux workstation.

As I constantly optimize my workflows, this repository will be under constant change to reflect my current way of working.

---

## 📦 What's Included

| Path | Target | What |
| --- | --- | --- |
| `.zshrc` | `~/.zshrc` | Zsh + Oh My Zsh, PATH, tools, aliases |
| `.p10k.zsh` | `~/.p10k.zsh` | Powerlevel10k prompt (nerdfont-v3) |
| `.zshrc.local.example` | `~/.zshrc.local` | Template for machine-local settings and secrets (never committed) |
| `nvim/` | `~/.config/nvim` | LazyVim config (Snacks picker/explorer, Blink completion) |
| `.config/herdr/config.toml` | `~/.config/herdr/config.toml` | [herdr](https://herdr.dev) terminal multiplexer |
| `.tmux.conf`, `.tmux-startup.sh` | `~/` | tmux config and session startup (`tmux` alias) |
| `install.sh` | | Bootstrap script for a new machine |

> No secrets live in this repo. Tokens, work aliases and hosts belong in `~/.zshrc.local`, which `.zshrc` sources last.

---

## 🚀 Getting Started

### Quick install (Debian/Ubuntu)

```bash
git clone https://github.com/YanPes/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh             # full setup
~/.dotfiles/install.sh --dry-run   # preview, changes nothing
~/.dotfiles/install.sh --links-only
```

It installs the apt packages (zsh, git, ripgrep, fd, fzf, zoxide, tmux, build tools), Neovim, lazygit, yazi, Oh My Zsh with Powerlevel10k and plugins, nvm with Node LTS and pnpm, and the tmux plugin manager. It symlinks the configs (existing files are moved to `*.backup.<timestamp>`), restores Neovim plugins from `lazy-lock.json` and switches the login shell to zsh. You can run it again safely: it skips any step that is already done.

The manual steps below do the same by hand.

### 1. Clone

```bash
git clone https://github.com/YanPes/dotfiles.git ~/.dotfiles
```

### 2. Zsh, Oh My Zsh and Powerlevel10k

```bash
# Oh My Zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

ZSH_CUSTOM=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
git clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

ln -sf ~/.dotfiles/.zshrc ~/.zshrc
ln -sf ~/.dotfiles/.p10k.zsh ~/.p10k.zsh
cp ~/.dotfiles/.zshrc.local.example ~/.zshrc.local   # then fill in
```

The prompt needs a [Nerd Font](https://www.nerdfonts.com/) in your terminal (e.g. MesloLGS NF).

### 3. Neovim (LazyVim)

Requires Neovim ≥ 0.11, `git`, `rg`, `fd` and a C compiler for Treesitter.

```bash
ln -sfn ~/.dotfiles/nvim ~/.config/nvim
nvim   # lazy.nvim installs everything on first start
```

### 4. herdr

```bash
mkdir -p ~/.config/herdr
ln -sf ~/.dotfiles/.config/herdr/config.toml ~/.config/herdr/config.toml
herdr plugin install ChmaraX/herdr-nvim   # nvim sidebar plugin
```

Plugin installs, logs and session state stay in `~/.config/herdr` and are not tracked.
