# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# --- Oh My Zsh ---------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting # must be the last plugin
)

source "$ZSH/oh-my-zsh.sh"

# --- PATH --------------------------------------------------------------------
typeset -U path PATH # drop duplicate entries

export PNPM_HOME="$HOME/.local/share/pnpm"
export BUN_INSTALL="$HOME/.bun"
export GOPATH="$HOME/go"
# Optional binary Node.js install: ~/.local/opt/node -> node-vX-linux-x64
export NODE_HOME="$HOME/.local/opt/node"

path=(
  "$HOME/.local/bin"
  "$PNPM_HOME"
  "$BUN_INSTALL/bin"
  "$HOME/.cargo/bin"
  $path
  /usr/local/bin
  /usr/local/go/bin
  "$GOPATH/bin"
  /opt/nvim-linux-x86_64/bin
)

# --- Tools -------------------------------------------------------------------
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
# A binary Node.js install takes precedence over nvm when present.
[ -d "$NODE_HOME/bin" ] && path=("$NODE_HOME/bin" $path)

[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# yazi: cd into the directory yazi was in when it exits
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < <(cat -- "$tmp"; printf '\0')
  [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

# --- Aliases -----------------------------------------------------------------
alias vi="nvim"
alias conf="cd ~/.config/nvim/"
alias docs="cd ~/docs/"
alias py="python3"
alias o="opencode"
alias co="copilot --yolo"
alias tmux="~/.tmux-startup.sh"

# --- Prompt ------------------------------------------------------------------
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# --- Machine-local overrides -------------------------------------------------
# Secrets, tokens, work aliases and hosts live here and are never committed.
# See .zshrc.local.example.
[[ ! -f ~/.zshrc.local ]] || source ~/.zshrc.local
