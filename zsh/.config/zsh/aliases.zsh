# Aliases. Anything relying on an optional tool is guarded with `has`,
# so this file works on a fresh machine before everything is installed.

# ─── Navigation ──────────────────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'
alias d='dirs -v | head -10'          # dir stack; jump with `cd -2` etc.
alias dots='cd ~/dotfiles'

# ─── Listing ─────────────────────────────────────────────────────────────────
if has eza; then
  alias ls='eza --group-directories-first --icons=auto'
  alias l='eza -l --group-directories-first --icons=auto --git'
  alias la='eza -la --group-directories-first --icons=auto --git'
  alias lsa='la'
  alias lt='eza --tree --level=2 --icons=auto --git-ignore'
  alias ltt='eza --tree --level=4 --icons=auto --git-ignore'
else
  if [[ -n $IS_MAC ]]; then alias ls='ls -G'; else alias ls='ls --color=auto --group-directories-first'; fi
  alias l='ls -lh'
  alias la='ls -lAh'
  alias lsa='la'
fi

# ─── Safer / nicer defaults ──────────────────────────────────────────────────
alias cp='cp -iv'
alias mv='mv -iv'
alias mkdir='mkdir -pv'
alias grep='grep --color=auto'
alias df='df -h'
alias du='du -h'
has bat   && alias cat='bat --paging=never --style=plain'
has btop  && alias top='btop'
has dust  && alias du='dust'

# ─── Editors ─────────────────────────────────────────────────────────────────
alias v='nvim'
alias vi='nvim'
alias vim='nvim'
alias zshrc='nvim ~/.zshrc'
alias nvimrc='nvim ~/.config/nvim'
alias reload='exec zsh'

# ─── Git ─────────────────────────────────────────────────────────────────────
alias g='git'
alias gs='git status -sb'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend --no-edit'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gl='git pull'
alias gf='git fetch --all --prune'
alias gd='git diff'
alias gds='git diff --staged'
alias gco='git checkout'
alias gsw='git switch'
alias gswc='git switch -c'
alias gb='git branch -vv'
alias gst='git stash'
alias gstp='git stash pop'
alias glog='git log --graph --pretty=format:"%C(yellow)%h%Creset %C(blue)%ad%Creset %s%C(auto)%d %C(dim)— %an%Creset" --date=short'
alias lg='lazygit'
has lazydocker && alias lzd='lazydocker'

# ─── tmux / sessions ─────────────────────────────────────────────────────────
alias t='tmux'
alias ta='tmux attach || tmux new -s main'
alias tl='tmux ls'
alias tk='tmux kill-session -t'

# ─── Misc tools ──────────────────────────────────────────────────────────────
has fastfetch && alias ff='fastfetch'
has spf       && alias fm='spf'
alias path='print -l $path'
alias ports='lsof -iTCP -sTCP:LISTEN -n -P'
alias myip='curl -s https://ifconfig.me; echo'
alias c='clear'
alias h='history 1 | tail -50'
alias please='sudo $(fc -ln -1)'      # rerun the last command with sudo

# ─── OS specific ─────────────────────────────────────────────────────────────
if [[ -n $IS_MAC ]]; then
  alias o='open'
  alias update='brew update && brew upgrade && brew cleanup'
  alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder'
  alias showhidden='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'
  alias hidehidden='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
elif [[ -n $IS_LINUX ]]; then
  alias o='xdg-open'
  if has paru; then alias update='paru -Syu'
  elif has yay; then alias update='yay -Syu'
  else alias update='sudo pacman -Syu'; fi
  # Same clipboard commands as macOS (GNOME on Wayland needs wl-clipboard).
  if has wl-copy; then
    alias pbcopy='wl-copy'
    alias pbpaste='wl-paste --no-newline'
  elif has xclip; then
    alias pbcopy='xclip -selection clipboard'
    alias pbpaste='xclip -selection clipboard -o'
  fi
fi
