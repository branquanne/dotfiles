# ~/.zshrc — shared across macOS, CachyOS and Ubuntu.
# Put machine-specific settings in ~/.zshrc.local (git doesn't track it).

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""

# Third-party plugins (zsh-autosuggestions, zsh-syntax-highlighting) are cloned into
# $ZSH_CUSTOM/plugins by ~/dotfiles/install.sh.
plugins=(git zsh-autosuggestions zsh-syntax-highlighting themes starship)
(( $+commands[zoxide] )) && plugins+=(zoxide)   # skip on machines without zoxide
plugins+=(history-substring-search sudo)
(( $+commands[fzf] )) && plugins+=(fzf)
plugins+=(colored-man-pages aliases)

source "$ZSH/oh-my-zsh.sh"

# --- User configuration ----------------------------------------------------

if (( $+commands[nvim] )); then
  export EDITOR=nvim
else
  export EDITOR=vim
fi
export VISUAL="$EDITOR"

[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)

# Per-machine overrides (not in the repo)
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
