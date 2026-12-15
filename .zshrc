if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

typeset -U path PATH

export PNPM_HOME="$HOME/.local/share/pnpm"
export BUN_INSTALL="$HOME/.bun"
export GOPATH="$HOME/go"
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

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
[ -d "$NODE_HOME/bin" ] && path=("$NODE_HOME/bin" $path)

[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < <(cat -- "$tmp"; printf '\0')
  [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

alias vi="nvim"
alias conf="cd ~/.config/nvim/"
alias docs="cd ~/docs/"
alias py="python3"
alias tmux="~/.tmux-startup.sh"

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

[[ ! -f ~/.zshrc.local ]] || source ~/.zshrc.local
