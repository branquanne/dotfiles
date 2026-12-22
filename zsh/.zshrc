# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# --- History -----------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

# --- Aliases -----------------------------------------------------------------

# ls
alias ls='eza --icons --group-directories-first'
alias lsa='eza -a --icons --group-directories-first'
alias ll='eza -la --git --icons --group-directories-first'
alias lt='eza -T -L 3 --icons --git-ignore'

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

# Neovim
alias v='nvim'
alias vi='nvim'
alias vim='nvim'

# quick-open config files
alias zshconf='$EDITOR ~/.zshrc'
alias tmuxconf='$EDITOR ~/.tmux.conf'
alias ghosttyconf='$EDITOR ~/.config/ghostty/config'
alias nvimconf='cd ~/.config/nvim && $EDITOR .'

# Lazygit
alias lg='lazygit'

# tmux
alias t='tmux'
alias ta='tmux attach || tmux new -s main'
alias tl='tmux ls'
alias tk='tmux kill-session -t'

# Python
alias python='python3'

# mkdir + cd in one go
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

source <(fzf --zsh)
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
eval "$(zoxide init zsh)"
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source ~/powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
