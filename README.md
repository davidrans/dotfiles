# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/): each top-level
directory is a package that gets symlinked into `$HOME`.

## Install
```
git clone --recurse-submodules https://github.com/davidrans/dotfiles.git
sudo apt install stow
cd dotfiles
rm ~/.bashrc
stow bash git rg tmux
mkdir -p ~/.local/share/nvim/site/pack/plugins/start
stow neovim
```

## neovim
Requires Neovim 0.12+, plus the
[tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md)
(0.26.1+) and a C compiler for nvim-treesitter to build parsers.

Plugins are git submodules under
`neovim/.local/share/nvim/site/pack/plugins/start/`.

### Add a new plugin
```
git submodule add https://github.com/tpope/vim-surround.git ./neovim/.local/share/nvim/site/pack/plugins/start/vim-surround
```

### Update all plugins
```
git submodule update --remote
```
