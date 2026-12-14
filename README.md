# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/): each top-level
directory is a package that gets symlinked into `$HOME`.

## Install
```
git clone --recurse-submodules https://github.com/davidrans/dotfiles.git
sudo apt install stow
cd dotfiles
rm ~/.bashrc
stow bash git rg tmux wezterm
mkdir -p ~/.local/share/nvim/site/pack/plugins/start
stow neovim
```

## neovim
Plugins are git submodules under
`neovim/.local/share/nvim/site/pack/plugins/start/`.

### Add a new plugin
```
git submodule add https://github.com/github/copilot.vim.git ./neovim/.local/share/nvim/site/pack/plugins/start/copilot.vim
```

### Update all plugins
```
git submodule update --remote
```
