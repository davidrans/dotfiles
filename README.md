# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/): each top-level
directory is a package that gets symlinked into `$HOME`.

## Install
```
git clone https://github.com/davidrans/dotfiles.git
sudo apt install stow
cd dotfiles
rm ~/.bashrc
stow bash git rg tmux neovim
```

## neovim
Requires Neovim 0.12+, plus the
[tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md)
(0.26.1+) and a C compiler for nvim-treesitter to build parsers.

Plugins are managed by Neovim's built-in `vim.pack` (`:help vim.pack`). They
are listed at the top of `init.lua`, and the exact version of each one is
pinned in `nvim-pack-lock.json`. On first start, Neovim installs every plugin
at its pinned version.

### Add a plugin
Add it to the `vim.pack.add()` list in `init.lua`, run `:restart`, and commit
`init.lua` and `nvim-pack-lock.json`.

### Remove a plugin
Remove it from the list, run `:restart`, then `:packdel <name>`. Commit both files.

### Update plugins
Run `:packupdate`, review the changes, and `:write` to apply them (`:quit` to
cancel). Then commit `nvim-pack-lock.json`.

### Revert an update
```
git checkout HEAD~1 -- neovim/.config/nvim/nvim-pack-lock.json
```
In Neovim, run `:restart`, then `:packupdate ++offline ++lockfile` and `:write`.
