# Shell functions.

# mkdir + cd
mkcd() { mkdir -p -- "$1" && cd -- "$1" }

# yazi: cd into the directory you were in when you quit (press q; Q quits without cd)
if has yazi; then
  y() {
    local tmp="$(mktemp -t yazi-cwd.XXXXXX)" cwd
    yazi "$@" --cwd-file="$tmp"
    cwd="$(command cat -- "$tmp")"
    [[ -n $cwd && $cwd != $PWD ]] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
fi

# Extract any archive: x file.tar.gz
x() {
  [[ -f $1 ]] || { echo "x: '$1' is not a file" >&2; return 1 }
  case $1 in
    *.tar.bz2|*.tbz2) tar xjf "$1" ;;
    *.tar.gz|*.tgz)   tar xzf "$1" ;;
    *.tar.xz|*.txz)   tar xJf "$1" ;;
    *.tar.zst)        tar --zstd -xf "$1" ;;
    *.tar)            tar xf "$1" ;;
    *.bz2)            bunzip2 "$1" ;;
    *.gz)             gunzip "$1" ;;
    *.zip)            unzip "$1" ;;
    *.7z)             7z x "$1" ;;
    *.rar)            unrar x "$1" ;;
    *) echo "x: don't know how to extract '$1'" >&2; return 1 ;;
  esac
}

if has fzf; then
  # Fuzzy-search file *contents* with ripgrep, open the match in nvim at that line.
  #   fr            → search everything        fr TODO  → start with a query
  fr() {
    local sel
    sel=$(rg --color=always --line-number --no-heading --smart-case "${*:-}" 2>/dev/null |
      fzf --ansi --delimiter : \
          --preview 'bat --color=always {1} --highlight-line {2} 2>/dev/null || cat {1}' \
          --preview-window 'up,60%,border-bottom,+{2}+3/3') || return
    nvim "${sel%%:*}" "+$(cut -d: -f2 <<< "$sel")"
  }

  # Fuzzy git branch switcher (includes remote branches)
  fbr() {
    local branch
    branch=$(git branch --all --sort=-committerdate --format='%(refname:short)' |
      grep -v HEAD | fzf --preview 'git log --oneline --graph --color=always -20 {}') || return
    git switch "${branch#origin/}"
  }

  # Fuzzy kill a process
  fkill() {
    local pid
    pid=$(ps -ef | sed 1d | fzf -m --header='select process(es) to kill' | awk '{print $2}') || return
    [[ -n $pid ]] && echo "$pid" | xargs kill -"${1:-15}"
  }

  # Pick a sesh session (tmux + zoxide) — same as prefix+o inside tmux
  if has sesh; then
    s() {
      local session
      session=$(sesh list --icons | fzf --ansi --no-sort --prompt='⚡ ' --height=40%) || return
      sesh connect "$session"
    }
  fi
fi

# ─── Dotfiles helpers ────────────────────────────────────────────────────────
# Pull the latest dotfiles and make nvim plugins match lazy-lock.json exactly.
# Run this after pulling on the *other* machine instead of :Lazy update.
dotsync() {
  git -C ~/dotfiles pull --rebase --autostash || return
  echo "→ restoring nvim plugins to lazy-lock.json…"
  nvim --headless '+Lazy! restore' +qa
  echo "✓ synced. Restart your shell with: reload"
}

# Commit and push everything in ~/dotfiles
dotpush() {
  git -C ~/dotfiles add -A &&
  git -C ~/dotfiles commit -m "${*:-update from $(hostname -s)}" &&
  git -C ~/dotfiles push
}
