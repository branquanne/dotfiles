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

# --- Aliases -----------------------------------------------------------------
# ls -> eza as a tree
alias ls='eza --tree --level=1 --group-directories-first --icons=auto'
alias l='ls -a'
alias ll='ls -lh'
alias la='ls -lha'

# navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'
alias dots='cd ~/dotfiles'

# safety + convenience
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'
alias mkdir='mkdir -p'
alias df='df -h'
alias du='du -h'
alias grep='grep --color=auto'
alias path='print -l $path'
alias reload='exec zsh'

# editor
if (( $+commands[nvim] )); then
  alias v='nvim'
  alias vim='nvim'
fi

# quick-open config files
alias zshconf='$EDITOR ~/.zshrc'
alias tmuxconf='$EDITOR ~/.tmux.conf'
alias ghosttyconf='$EDITOR ~/.config/ghostty/config'
alias nvimconf='cd ~/.config/nvim && $EDITOR .'

# bat (Ubuntu ships it as batcat)
(( $+commands[batcat] && ! $+commands[bat] )) && alias bat='batcat'
if (( $+commands[bat] || $+commands[batcat] )); then
  alias cat='bat --paging=never --style=plain'
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT='-c'
fi

# fd (Ubuntu ships it as fdfind)
(( $+commands[fdfind] && ! $+commands[fd] )) && alias fd='fdfind'

# git
if (( $+commands[git] )); then
  alias g='git'
  alias gs='git status -sb'
  alias ga='git add'
  alias gaa='git add --all'
  alias gc='git commit'
  alias gcm='git commit -m'
  alias gca='git commit --amend'
  alias gco='git checkout'
  alias gsw='git switch'
  alias gb='git branch'
  alias gd='git diff'
  alias gds='git diff --staged'
  alias gp='git push'
  alias gpl='git pull'
  alias gf='git fetch'
  alias gl='git log --oneline --graph --decorate -20'
  alias gla='git log --oneline --graph --decorate --all'
  alias gst='git stash'
  alias gstp='git stash pop'
fi
(( $+commands[lazygit] )) && alias lg='lazygit'

# tmux
if (( $+commands[tmux] )); then
  alias t='tmux'
  alias ta='tmux attach || tmux new -s main'
  alias tl='tmux ls'
  alias tk='tmux kill-session -t'
fi

# misc tools
(( $+commands[btop] )) && alias top='btop'
(( $+commands[dust] )) && alias dus='dust -d 1'
(( $+commands[tldr] )) && alias help='tldr'
(( $+commands[python3] )) && alias py='python3'
alias myip='curl -s https://ifconfig.me; echo'
alias ports='lsof -iTCP -sTCP:LISTEN -n -P'

# macOS-only
if [[ "$OSTYPE" == darwin* ]]; then
  alias brewup='brew update && brew upgrade && brew cleanup'
  alias o='open .'
  alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder'
fi

# mkdir + cd in one go
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# --- Auto ls on cd -----------------------------------------------------------
# chpwd runs after every directory change (cd, z, pushd, autocd, ...)
autoload -Uz add-zsh-hook
_auto_ls() { [[ -o interactive ]] && ls; }
add-zsh-hook chpwd _auto_ls

# --- Tool integrations -------------------------------------------------------
# zoxide: `z foo` jumps to the best-matching dir, `zi` picks with fzf
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# fzf: Ctrl-R history, Ctrl-T files, Alt-C dirs
if (( $+commands[fzf] )); then
  source <(fzf --zsh 2>/dev/null) 2>/dev/null
  (( $+commands[fd] )) && {
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
  }
fi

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
