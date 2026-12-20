# ~/.zshrc — shared across macOS, CachyOS and Ubuntu.
# Machine-specific settings go in ~/.zshrc.local (not tracked by git).

# --- Homebrew (macOS) --------------------------------------------------------
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

# --- Environment -------------------------------------------------------------
typeset -U path
[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)

if (( $+commands[nvim] )); then export EDITOR=nvim; else export EDITOR=vim; fi
export VISUAL="$EDITOR"

# --- History -----------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks

setopt autocd interactive_comments
bindkey -e

# --- Completion (built-in) ---------------------------------------------------
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# --- Plugins -----------------------------------------------------------------
# Installed by the package manager: brew, pacman or apt.
_load() {
  local dir
  for dir in "$HOMEBREW_PREFIX/share" /usr/share/zsh/plugins /usr/share; do
    [[ -f "$dir/$1/$1.zsh" ]] && { source "$dir/$1/$1.zsh"; return; }
  done
}
_load zsh-autosuggestions
_load zsh-syntax-highlighting   # must be sourced last
unfunction _load

# --- Prompt ------------------------------------------------------------------
(( $+commands[starship] )) && eval "$(starship init zsh)"

# --- Per-machine overrides ---------------------------------------------------
if [[ -f "$HOME/.zshrc.local" ]]; then source "$HOME/.zshrc.local"; fi
