#!/usr/bin/env bash
#
# Bootstrap a new machine with these dotfiles.
#
#   ./install.sh                 full setup
#   ./install.sh --links-only    only (re)create the symlinks
#   ./install.sh --upgrade       update Neovim, lazygit and yazi to their latest releases
#   ./install.sh --dry-run       print what would happen
#
# Or on a fresh machine without a clone:
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/YanPes/dotfiles/main/install.sh)"
#
# Safe to re-run: every step skips work that is already done.

set -euo pipefail

REPO_URL="https://github.com/YanPes/dotfiles.git"
DOTFILES="${DOTFILES:-$HOME/.dotfiles}"
DRY_RUN=0
LINKS_ONLY=0
UPGRADE=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --links-only) LINKS_ONLY=1 ;;
    --upgrade) UPGRADE=1 ;;
    -h | --help)
      sed -n '3,13p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [ -t 1 ]; then
  BOLD=$'\e[1m' DIM=$'\e[2m' BLUE=$'\e[34m' GREEN=$'\e[32m' YELLOW=$'\e[33m' RED=$'\e[31m' RESET=$'\e[0m'
else
  BOLD="" DIM="" BLUE="" GREEN="" YELLOW="" RED="" RESET=""
fi

STEP=0
NOTES=()

step() { STEP=$((STEP + 1)); printf '\n%s%s[%d]%s %s%s\n' "$BOLD" "$BLUE" "$STEP" "$RESET" "$BOLD$1" "$RESET"; }
ok() { printf '  %s✓%s %s\n' "$GREEN" "$RESET" "$1"; }
skip() { printf '  %s· %s%s\n' "$DIM" "$1" "$RESET"; }
warn() { printf '  %s!%s %s\n' "$YELLOW" "$RESET" "$1"; }
die() { printf '%s✗ %s%s\n' "$RED" "$1" "$RESET" >&2; exit 1; }
note() { NOTES+=("$1"); }
has() { command -v "$1" >/dev/null 2>&1; }

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '  %s$ %s%s\n' "$DIM" "$*" "$RESET"
  else
    "$@"
  fi
}

sudo_run() {
  if [ "$(id -u)" -eq 0 ]; then run "$@"; else run sudo "$@"; fi
}

case "$(uname -m)" in
  x86_64 | amd64) ARCH=x86_64 ;;
  aarch64 | arm64) ARCH=arm64 ;;
  *) die "Unsupported architecture: $(uname -m)" ;;
esac

github_latest_tag() {
  curl -fsSL "https://api.github.com/repos/$1/releases/latest" | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n1
}

link() {
  local src="$DOTFILES/$1" dest="$2"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    skip "$dest already linked"
    return
  fi
  run mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local backup="$dest.backup.$(date +%Y%m%d%H%M%S)"
    run mv "$dest" "$backup"
    warn "moved existing $dest to $backup"
  fi
  run ln -s "$src" "$dest"
  ok "$dest → $src"
}

ensure_repo() {
  step "Dotfiles repository"
  local here
  here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
  if [ -n "$here" ] && [ -f "$here/.zshrc" ] && [ -d "$here/nvim" ]; then
    DOTFILES="$here"
    ok "using $DOTFILES"
  elif [ -d "$DOTFILES/.git" ]; then
    ok "using $DOTFILES"
  else
    has git || die "git is required to clone the repository"
    run git clone "$REPO_URL" "$DOTFILES"
    ok "cloned into $DOTFILES"
  fi
}

install_packages() {
  step "System packages"
  has apt-get || die "Only apt-based systems (Debian/Ubuntu) are supported. Use --links-only elsewhere."
  local pkgs=(zsh git curl wget unzip build-essential ripgrep fd-find fzf zoxide tmux python3 python3-pip python3-venv)
  sudo_run apt-get update -qq
  sudo_run env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${pkgs[@]}"
  ok "${pkgs[*]}"

  run mkdir -p "$HOME/.local/bin"
  if ! has fd && has fdfind; then
    run ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
    ok "fd → fdfind"
  fi
}

install_neovim() {
  step "Neovim"
  local dir="/opt/nvim-linux-$ARCH" current="" latest=""
  [ -x "$dir/bin/nvim" ] && current="$("$dir/bin/nvim" --version | head -n1 | awk '{print $2}')"
  [ -n "$current" ] && [ "$UPGRADE" -eq 1 ] && latest="$(github_latest_tag neovim/neovim)" || true
  if [ -n "$current" ] && { [ "$UPGRADE" -eq 0 ] || [ "$current" = "$latest" ] || [ -z "$latest" ]; }; then
    skip "Neovim $current already installed"
  else
    local tmp
    tmp="$(mktemp -d)"
    run curl -fsSL -o "$tmp/nvim.tar.gz" "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$ARCH.tar.gz"
    sudo_run rm -rf "$dir"
    sudo_run tar -C /opt -xzf "$tmp/nvim.tar.gz"
    rm -rf "$tmp"
    ok "Neovim ${latest:-latest}${current:+ (was $current)} in $dir"
  fi
  run ln -sf "$dir/bin/nvim" "$HOME/.local/bin/nvim"
}

install_lazygit() {
  step "lazygit"
  local tag arch tmp current=""
  has lazygit && current="v$(lazygit --version | sed -n 's/.*[^-]version=\([^,]*\).*/\1/p')"
  if [ -n "$current" ] && [ "$UPGRADE" -eq 0 ]; then
    skip "already installed"
    return
  fi
  tag="$(github_latest_tag jesseduffield/lazygit)" || true
  [ -n "$tag" ] || { warn "could not resolve latest version, skipping"; return; }
  if [ "$current" = "$tag" ]; then
    skip "lazygit $tag is the latest"
    return
  fi
  [ "$ARCH" = x86_64 ] && arch=x86_64 || arch=arm64
  tmp="$(mktemp -d)"
  run curl -fsSL -o "$tmp/lazygit.tar.gz" "https://github.com/jesseduffield/lazygit/releases/download/$tag/lazygit_${tag#v}_Linux_$arch.tar.gz"
  run tar -C "$tmp" -xzf "$tmp/lazygit.tar.gz" lazygit
  run install -m 755 "$tmp/lazygit" "$HOME/.local/bin/lazygit"
  rm -rf "$tmp"
  ok "lazygit $tag"
}

install_yazi() {
  step "yazi"
  local target tmp current="" latest=""
  has yazi && current="v$(yazi --version | awk '/Version:/ {print $2; exit}')"
  if [ -n "$current" ] && [ "$UPGRADE" -eq 0 ]; then
    skip "already installed"
    return
  fi
  if [ -n "$current" ]; then
    latest="$(github_latest_tag sxyazi/yazi)" || true
    if [ -z "$latest" ] || [ "$current" = "$latest" ]; then
      skip "yazi $current is the latest"
      return
    fi
  fi
  [ "$ARCH" = x86_64 ] && target=x86_64-unknown-linux-gnu || target=aarch64-unknown-linux-gnu
  tmp="$(mktemp -d)"
  run curl -fsSL -o "$tmp/yazi.zip" "https://github.com/sxyazi/yazi/releases/latest/download/yazi-$target.zip"
  run unzip -q "$tmp/yazi.zip" -d "$tmp"
  run install -m 755 "$tmp/yazi-$target/yazi" "$tmp/yazi-$target/ya" "$HOME/.local/bin/"
  rm -rf "$tmp"
  ok "yazi ${latest:-latest}"
}

install_oh_my_zsh() {
  step "Oh My Zsh, Powerlevel10k and plugins"
  if [ -d "$HOME/.oh-my-zsh" ]; then
    skip "Oh My Zsh already installed"
  else
    run env RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    ok "Oh My Zsh"
  fi

  local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  clone_once https://github.com/romkatv/powerlevel10k.git "$custom/themes/powerlevel10k"
  clone_once https://github.com/zsh-users/zsh-autosuggestions "$custom/plugins/zsh-autosuggestions"
  clone_once https://github.com/zsh-users/zsh-syntax-highlighting "$custom/plugins/zsh-syntax-highlighting"
}

clone_once() {
  if [ -d "$2" ]; then
    skip "$(basename "$2") already present"
  else
    run git clone --depth=1 -q "$1" "$2"
    ok "$(basename "$2")"
  fi
}

install_node() {
  step "Node.js (nvm, LTS) and pnpm"
  export NVM_DIR="$HOME/.nvm"
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    skip "nvm already installed"
  else
    local tag
    tag="$(github_latest_tag nvm-sh/nvm)" || true
    [ -n "$tag" ] || tag="v0.40.3"
    run env PROFILE=/dev/null bash -c "$(curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$tag/install.sh")"
    ok "nvm $tag"
  fi

  [ "$DRY_RUN" -eq 1 ] && { skip "would install Node LTS and enable pnpm"; return; }

  set +u
  # shellcheck disable=SC1091
  . "$NVM_DIR/nvm.sh" || true
  if nvm install --lts >/dev/null 2>&1 && nvm alias default 'lts/*' >/dev/null; then
    ok "Node $(node --version)"
  else
    warn "Node install failed; run: nvm install --lts"
  fi
  if ! has pnpm; then
    corepack enable pnpm >/dev/null 2>&1 && ok "pnpm via corepack" || warn "could not enable pnpm"
  else
    skip "pnpm already available"
  fi
  set -u
}

install_tmux_plugins() {
  step "tmux plugin manager"
  clone_once https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  if [ "$DRY_RUN" -eq 0 ] && [ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]; then
    TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/" "$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null 2>&1 \
      && ok "tmux plugins installed" || note "Open tmux and press prefix + I to install plugins."
  fi
}

create_links() {
  step "Symlinks"
  link .zshrc "$HOME/.zshrc"
  link .p10k.zsh "$HOME/.p10k.zsh"
  link nvim "$HOME/.config/nvim"
  link .config/herdr/config.toml "$HOME/.config/herdr/config.toml"
  link .tmux.conf "$HOME/.tmux.conf"
  link .tmux-startup.sh "$HOME/.tmux-startup.sh"

  if [ -f "$HOME/.zshrc.local" ]; then
    skip "~/.zshrc.local already exists"
  else
    run cp "$DOTFILES/.zshrc.local.example" "$HOME/.zshrc.local"
    ok "created ~/.zshrc.local from template"
    note "Fill in secrets and machine-specific aliases in ~/.zshrc.local."
  fi
}

setup_herdr() {
  step "herdr"
  if has herdr; then
    run herdr plugin install ChmaraX/herdr-nvim || warn "plugin install failed"
    ok "herdr-nvim plugin"
  else
    skip "herdr not installed"
    note "Install herdr (https://herdr.dev), then run: herdr plugin install ChmaraX/herdr-nvim"
  fi
}

sync_neovim_plugins() {
  step "Neovim plugins"
  local nvim="$HOME/.local/bin/nvim"
  has nvim && nvim="$(command -v nvim)"
  if [ -x "$nvim" ] || [ "$DRY_RUN" -eq 1 ]; then
    run "$nvim" --headless "+Lazy! restore" +qa >/dev/null 2>&1 && ok "plugins restored from lazy-lock.json" \
      || note "Neovim plugin sync failed; open nvim and run :Lazy restore."
  else
    warn "nvim not found, skipping"
  fi
}

set_default_shell() {
  step "Default shell"
  local zsh_path
  zsh_path="$(command -v zsh || true)"
  if [ -z "$zsh_path" ]; then
    warn "zsh not found"
  elif [ "$(basename "${SHELL:-}")" = zsh ]; then
    skip "already zsh"
  else
    run chsh -s "$zsh_path" && ok "changed to $zsh_path" || note "Could not change shell. Run: chsh -s $zsh_path"
  fi
}

summary() {
  printf '\n%s%s✓ Done.%s\n' "$BOLD" "$GREEN" "$RESET"
  note "Use a Nerd Font (e.g. MesloLGS NF) in your terminal for the prompt and icons."
  printf '\n%sNext steps:%s\n' "$BOLD" "$RESET"
  for n in "${NOTES[@]}"; do printf '  • %s\n' "$n"; done
  printf '  • Start a new shell: exec zsh\n'
}

printf '%s%sdotfiles installer%s %s(%s, %s)%s\n' "$BOLD" "$BLUE" "$RESET" "$DIM" "$(uname -s)" "$ARCH" "$RESET"
[ "$DRY_RUN" -eq 1 ] && warn "dry run: nothing will be changed"

ensure_repo
if [ "$UPGRADE" -eq 1 ]; then
  [ "$(id -u)" -ne 0 ] && [ "$DRY_RUN" -eq 0 ] && { sudo -v || die "sudo is required"; }
  install_neovim
  install_lazygit
  install_yazi
  sync_neovim_plugins
  summary
  exit 0
fi
create_links
if [ "$LINKS_ONLY" -eq 0 ]; then
  [ "$(id -u)" -ne 0 ] && [ "$DRY_RUN" -eq 0 ] && { sudo -v || die "sudo is required"; }
  install_packages
  install_neovim
  install_lazygit
  install_yazi
  install_oh_my_zsh
  install_node
  install_tmux_plugins
  setup_herdr
  sync_neovim_plugins
  set_default_shell
fi
summary
