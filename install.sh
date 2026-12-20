#!/usr/bin/env bash
# Symlink these dotfiles into $HOME with GNU stow.
#
#   ./install.sh                # pick packages automatically for this machine
#   ./install.sh zsh nvim       # stow only the packages you name
#   ./install.sh --uninstall    # remove the symlinks
#
# It's safe to run more than once. Any real file that's in the way is moved to
# ~/.dotfiles-backup/<timestamp>/ first.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
OS="$(uname -s)"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*"; }
die()  { printf '\033[1;31mxx\033[0m  %s\n' "$*" >&2; exit 1; }

install_hint() {
  case "$OS" in
    Darwin) echo "brew install $1" ;;
    Linux)
      if   command -v pacman >/dev/null; then echo "sudo pacman -S $1"
      elif command -v apt    >/dev/null; then echo "sudo apt install $1"
      else echo "install '$1' with your package manager"; fi ;;
  esac
}

for cmd in git stow zsh; do
  command -v "$cmd" >/dev/null || die "'$cmd' is not installed. Run: $(install_hint "$cmd")"
done

# --- Choose packages ---------------------------------------------------------
UNINSTALL=0
if [[ "${1:-}" == "--uninstall" ]]; then UNINSTALL=1; shift; fi

if [[ $# -gt 0 ]]; then
  PACKAGES=("$@")
else
  PACKAGES=(zsh nvim)
  case "$OS" in
    Darwin) PACKAGES+=(ghostty ghostty-macos) ;;
    Linux)
      # Only desktops get the Ghostty config. A headless server doesn't need it.
      if command -v ghostty >/dev/null || [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]; then
        PACKAGES+=(ghostty ghostty-linux)
      fi ;;
  esac
fi

for p in "${PACKAGES[@]}"; do
  [[ -d "$DOTFILES/$p" ]] || die "unknown package: $p"
done

if (( UNINSTALL )); then
  info "Unstowing: ${PACKAGES[*]}"
  stow -d "$DOTFILES" -t "$HOME" -D "${PACKAGES[@]}"
  exit 0
fi

# --- Oh My Zsh + third-party plugins ----------------------------------------
if [[ " ${PACKAGES[*]} " == *" zsh "* ]]; then
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    info "Installing Oh My Zsh"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
      "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi
  ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  for repo in zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting; do
    name="${repo#*/}"
    if [[ ! -d "$ZSH_CUSTOM/plugins/$name" && ! -d "$HOME/.oh-my-zsh/plugins/$name" ]]; then
      info "Cloning $name"
      git clone --depth=1 "https://github.com/$repo" "$ZSH_CUSTOM/plugins/$name"
    fi
  done
  for opt in zoxide fzf; do
    command -v "$opt" >/dev/null || warn "optional: '$opt' not found (its omz plugin is skipped). $(install_hint "$opt")"
  done
fi

# --- Back up anything that would block stow ---------------------------------
backup() {  # $1 = path relative to $HOME
  local target="$HOME/$1"
  mkdir -p "$BACKUP/$(dirname "$1")"
  mv "$target" "$BACKUP/$1"
  warn "backed up ~/$1 -> $BACKUP/$1"
}

for p in "${PACKAGES[@]}"; do
  # A real ~/.config/nvim directory is moved aside as a whole, so stow can
  # replace it with one directory symlink (new files then land in the repo).
  if [[ "$p" == nvim && -d "$HOME/.config/nvim" && ! -L "$HOME/.config/nvim" ]]; then
    backup ".config/nvim"
  fi
  while IFS= read -r -d '' f; do
    rel="${f#"$DOTFILES/$p/"}"
    if [[ -e "$HOME/$rel" || -L "$HOME/$rel" ]] && [[ "$(readlink -f "$HOME/$rel")" != "$(readlink -f "$f")" ]]; then
      backup "$rel"
    fi
  done < <(find "$DOTFILES/$p" -type f ! -name '.DS_Store' -print0)
done

# On macOS, Ghostty also reads this file *after* ~/.config/ghostty and lets it
# override anything there. Move it aside so the repo config is the only one used.
MAC_GHOSTTY="Library/Application Support/com.mitchellh.ghostty/config.ghostty"
if [[ "$OS" == Darwin && " ${PACKAGES[*]} " == *" ghostty "* && -f "$HOME/$MAC_GHOSTTY" && ! -L "$HOME/$MAC_GHOSTTY" ]]; then
  backup "$MAC_GHOSTTY"
fi

# --- Stow -----------------------------------------------------------------------
mkdir -p "$HOME/.config"
info "Stowing: ${PACKAGES[*]}"
stow -d "$DOTFILES" -t "$HOME" --restow "${PACKAGES[@]}"

# --- Post-install checks ------------------------------------------------------
if command -v nvim >/dev/null; then
  ver="$(nvim --version | head -1 | grep -oE '[0-9]+\.[0-9]+' | head -1)"
  if [[ "$(printf '%s\n' 0.11 "$ver" | sort -V | head -1)" != 0.11 ]]; then
    warn "Neovim $ver is older than 0.11, which NvChad needs. On Ubuntu, use the official release or AppImage instead of apt's version."
  fi
fi
if [[ "$(basename "${SHELL:-}")" != zsh ]]; then
  warn "zsh isn't your login shell. Switch with: chsh -s \"$(command -v zsh)\""
fi
info "Done. Open a new shell (or run: exec zsh)."
