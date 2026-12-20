# dotfiles

Managed with [GNU stow](https://www.gnu.org/software/stow/). Each top-level folder is a
package whose contents mirror `$HOME`.

| Package         | Links                                         | Used on        |
|-----------------|-----------------------------------------------|----------------|
| `zsh`           | `~/.zshrc`, `~/.zshenv`                       | everywhere     |
| `nvim`          | `~/.config/nvim` (NvChad)                     | everywhere     |
| `ghostty`       | `~/.config/ghostty/config.ghostty` (shared)   | desktops       |
| `ghostty-macos` | `~/.config/ghostty/platform.ghostty`          | macOS          |
| `ghostty-linux` | `~/.config/ghostty/platform.ghostty`          | Linux desktops |

The shared Ghostty config ends with `config-file = ?platform.ghostty`. Each machine
stows only the platform file it needs, so the config has no OS checks.

## Setup on a new machine

```sh
# prerequisites
#   macOS:   brew install stow git zsh
#   CachyOS: sudo pacman -S stow git zsh neovim fzf zoxide
#   Ubuntu:  sudo apt install stow git zsh fzf zoxide   (+ Neovim >= 0.11, see below)

git clone git@github.com:<you>/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install.sh
```

`install.sh` does the following:
- picks the packages for this machine (a headless Linux server gets only `zsh` and `nvim`)
- installs Oh My Zsh and clones `zsh-autosuggestions` and `zsh-syntax-highlighting` if they're missing
- moves any conflicting files to `~/.dotfiles-backup/<timestamp>/`
- runs `stow --restow`

It's safe to run more than once. You can also name packages yourself:
`./install.sh zsh nvim`. To remove the links, run `./install.sh --uninstall`.

**Ubuntu + Neovim:** apt's Neovim is too old for NvChad v2.5. Install a release from
https://github.com/neovim/neovim/releases (tarball or AppImage) instead.

## Day to day

The files in `$HOME` are symlinks into this repo. Edit them anywhere, then commit.
`lazy-lock.json` is tracked, so `:Lazy restore` on another machine installs the same
plugin versions.

Machine-specific shell settings go in `~/.zshrc.local`, which git doesn't track.
