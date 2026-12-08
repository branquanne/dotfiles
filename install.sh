#!/usr/bin/env bash
# Symlink dotfiles into $HOME with GNU stow. Safe to re-run.
#   ./install.sh              → all packages
#   ./install.sh nvim tmux    → just these
# Anything already in the way (a real file/dir, not one of our symlinks) is moved
# to ~/.dotfiles-backup/<timestamp>/ instead of being overwritten.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ALL=(zsh git nvim tmux ghostty starship lazygit)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

command -v stow >/dev/null || { echo "stow is not installed (brew install stow / sudo pacman -S stow)"; exit 1; }

# IMPORTANT: if ~/.config doesn't exist, stow would "fold" it and symlink the
# whole ~/.config into this repo — then every app writes its junk into git.
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share" "$HOME/.local/state" "$HOME/.cache"

backup() {
  local rel=$1
  mkdir -p "$BACKUP/$(dirname "$rel")"
  mv "$HOME/$rel" "$BACKUP/$rel"
  echo "  moved ~/$rel → $BACKUP/$rel"
}

# The things stow will create: top-level files in each package, and each
# app directory under .config (whole directory, so no stale leftovers remain).
targets() {
  local pkg=$1 p
  for p in "$DOTFILES/$pkg"/.[!.]* "$DOTFILES/$pkg"/*; do
    [[ -e $p ]] || continue
    if [[ $(basename "$p") == .config ]]; then
      for c in "$p"/*; do [[ -e $c ]] && echo ".config/$(basename "$c")"; done
    else
      basename "$p"
    fi
  done
}

cd "$DOTFILES"
for pkg in "${@:-${ALL[@]}}"; do
  [[ -d $pkg ]] || { echo "no such package: $pkg"; continue; }
  echo "• $pkg"
  while IFS= read -r rel; do
    dest="$HOME/$rel"
    if [[ -L $dest ]]; then
      # our own symlink → fine; someone else's → back it up
      [[ $(readlink -f "$dest" 2>/dev/null) == "$DOTFILES"/* ]] || backup "$rel"
    elif [[ -e $dest ]]; then
      backup "$rel"
    fi
  done < <(targets "$pkg")
  stow --restow --target="$HOME" "$pkg"
done

echo "✓ done."
[[ -d $BACKUP ]] && echo "  old files are in $BACKUP"
cat <<'EOF'

Next steps on a new machine:
  1. install packages:   brew bundle --file=~/dotfiles/Brewfile   (mac)
                         see ~/dotfiles/packages-arch.txt           (CachyOS)
  2. exec zsh
  3. nvim  → wait for plugins, then  :MasonInstallAll
EOF
