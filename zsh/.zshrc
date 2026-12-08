# ~/.zshrc — shared by macOS and Linux (CachyOS). Managed in ~/dotfiles via stow.
# Machine-specific stuff (secrets, work paths) goes in ~/.zshrc.local (not in git).

# ─── Platform detection ──────────────────────────────────────────────────────
case "$OSTYPE" in
  darwin*) IS_MAC=1 ;;
  linux*)  IS_LINUX=1 ;;
esac
has() { (( $+commands[$1] )) }

# ─── Environment ─────────────────────────────────────────────────────────────
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

if [[ -n $IS_MAC && -d /opt/homebrew ]]; then
  # Same as `brew shellenv`, without spawning brew on every shell start.
  export HOMEBREW_PREFIX=/opt/homebrew HOMEBREW_CELLAR=/opt/homebrew/Cellar HOMEBREW_REPOSITORY=/opt/homebrew
  path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
fi

typeset -U path fpath                     # no duplicate entries
path=("$HOME/.local/bin" "$HOME/bin" $path)

export EDITOR=nvim VISUAL=nvim
export PAGER=less LESS='-R --mouse -i'
# lazygit uses ~/Library/Application Support on macOS; force the same path on both OSes.
export LG_CONFIG_FILE="$XDG_CONFIG_HOME/lazygit/config.yml"
has bat && export MANPAGER="sh -c 'col -bx | bat -l man -p'" MANROFFOPT='-c'
has delta && export GIT_PAGER=delta

# ─── History ─────────────────────────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE \
       HIST_REDUCE_BLANKS HIST_VERIFY

# ─── Shell options ───────────────────────────────────────────────────────────
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT \
       INTERACTIVE_COMMENTS NO_BEEP GLOB_DOTS
WORDCHARS=${WORDCHARS//[\/]}              # Ctrl-W stops at path separators

# ─── Completion ──────────────────────────────────────────────────────────────
mkdir -p "$XDG_CACHE_HOME/zsh"
autoload -Uz compinit
_zcomp="$XDG_CACHE_HOME/zsh/zcompdump"
# Full rebuild at most once a day; otherwise trust the cache (fast startup).
_zstale=($_zcomp(N.mh+24))
if (( $#_zstale )) || [[ ! -f $_zcomp ]]; then compinit -d "$_zcomp"; else compinit -C -d "$_zcomp"; fi
unset _zcomp _zstale

zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'   # case-insensitive, fuzzy-ish
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{blue}-- %d --%f'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"
bindkey -M menuselect '^[[Z' reverse-menu-complete   # Shift-Tab goes back

# ─── Plugins (Homebrew on mac, pacman on Arch/CachyOS, apt on Debian) ────────
_load_plugin() {
  local name=$1 f
  for f in \
    "$HOMEBREW_PREFIX/share/$name/$name.zsh" \
    "/usr/share/zsh/plugins/$name/$name.zsh" \
    "/usr/share/$name/$name.zsh"; do
    [[ -r $f ]] && { source "$f"; return 0 }
  done
  return 1
}

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=30
_load_plugin zsh-autosuggestions
_load_plugin zsh-syntax-highlighting          # must come before substring-search
if _load_plugin zsh-history-substring-search; then
  HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
  bindkey '^[[A' history-substring-search-up   # ↑ / ↓ : search history by what you typed
  bindkey '^[OA' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OB' history-substring-search-down
  bindkey '^P'   history-substring-search-up
  bindkey '^N'   history-substring-search-down
fi
unfunction _load_plugin

# ─── Key bindings ────────────────────────────────────────────────────────────
bindkey -e                                    # emacs-style line editing
bindkey '^[[1;5C' forward-word                # Ctrl-→
bindkey '^[[1;5D' backward-word               # Ctrl-←
bindkey '^[[1;3C' forward-word                # Alt-→
bindkey '^[[1;3D' backward-word               # Alt-←
bindkey '^[[H'    beginning-of-line
bindkey '^[[F'    end-of-line
bindkey '^[[3~'   delete-char
bindkey '^ '      autosuggest-accept          # Ctrl-Space accepts the suggestion
autoload -Uz edit-command-line; zle -N edit-command-line
bindkey '^X^E' edit-command-line              # Ctrl-X Ctrl-E: edit command in nvim

# ─── Tools ───────────────────────────────────────────────────────────────────
if has fzf; then
  if has fd; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  elif has rg; then
    export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  fi
  export FZF_DEFAULT_OPTS='--height=50% --layout=reverse --border=rounded --info=inline-right
    --bind=ctrl-/:toggle-preview,ctrl-d:half-page-down,ctrl-u:half-page-up'
  if has bat; then
    export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
  else
    export FZF_CTRL_T_OPTS="--preview 'head -300 {}'"
  fi
  has eza && export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons --color=always {}'"
  source <(fzf --zsh)   # Ctrl-R history, Ctrl-T files, Alt-C cd
fi

has mise     && eval "$(mise activate zsh)"
has zoxide   && eval "$(zoxide init zsh)"       # z <dir>, zi = interactive
has starship && eval "$(starship init zsh)"

# ─── Aliases & functions ─────────────────────────────────────────────────────
for f in "$XDG_CONFIG_HOME"/zsh/{aliases,functions}.zsh; do
  [[ -r $f ]] && source "$f"
done
unset f

# ─── Machine-local overrides (not tracked) ───────────────────────────────────
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
