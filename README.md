# dotfiles

macOS + CachyOS (GNOME), managed with GNU stow. Each top-level folder is a stow
package that mirrors `$HOME`.

## New machine

```sh
git clone <this repo> ~/dotfiles
cd ~/dotfiles
brew bundle --file=Brewfile          # mac   (or run the commands in packages-arch.txt)
./install.sh                         # backs up conflicts, then stows everything
exec zsh
nvim                                 # let lazy install plugins, then :MasonInstallAll
```

## Keeping nvim identical on both machines

- `lazy-lock.json` **is committed**. Update plugins on one machine only
  (`:Lazy update`), commit, then on the other machine run `dotsync`
  (= `git pull` + `:Lazy restore`). Running `:Lazy update` on both machines is
  what makes them drift and conflict.
- Plugins, Mason binaries and the base46 theme cache live in `~/.local/share/nvim`
  and are built **per machine** — never put them in git. `init.lua` rebuilds the
  theme cache automatically when `chadrc.lua` changes.
- Mason tools are listed in `chadrc.lua` → `M.mason.pkgs`; `:MasonInstallAll`
  installs the right binary for each OS.
- Linux needs `wl-clipboard` for the system clipboard, and `tree-sitter-cli` +
  `gcc` for treesitter parsers.

## Machine-local files (not tracked)

| file | for |
| --- | --- |
| `~/.zshrc.local` | secrets, PATHs for one machine |
| `~/.gitconfig.local` | work email, signing key |
| `~/.config/ghostty/local.conf` | e.g. `font-size = 14` on the desktop |

## Cheat sheet

| | |
| --- | --- |
| `↑` / `↓` | history search for what you've typed |
| `Ctrl-R` / `Ctrl-T` / `Alt-C` | fzf history / file / cd |
| `Ctrl-Space` | accept autosuggestion |
| `z foo`, `zi` | zoxide jump |
| `fr [query]` | ripgrep → open match in nvim |
| `fbr`, `fkill`, `s` | fuzzy branch / kill / sesh session |
| `y` | yazi, cd on exit |
| `lg`, `gs`, `gd`, `glog` | git |
| `dotsync`, `dotpush` | sync dotfiles |
| tmux `C-a` | prefix — `\|` `-` split, `hjkl` move, `g` lazygit, `o` sesh, `f` scratch |
