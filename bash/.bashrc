# ~/.bashrc: executed by bash(1) for non-login shells.

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

####
# PATH
####
# Homebrew (macOS or Linux), if installed
for brew in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [ -x "$brew" ] && eval "$("$brew" shellenv)" && break
done
unset brew

# Rust toolchain, if installed
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# fzf installed from git into ~/.fzf
[ -d "$HOME/.fzf/bin" ] && PATH="$PATH:$HOME/.fzf/bin"

# Node: nvm and pnpm, if installed
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

export PNPM_HOME="$HOME/.local/share/pnpm"
if [ -d "$PNPM_HOME" ]; then
  case ":$PATH:" in
    *":$PNPM_HOME/bin:"*) ;;
    *) export PATH="$PNPM_HOME/bin:$PATH" ;;
  esac
fi

# ~/.local/bin goes first so uv's Python wins over Homebrew's
export PATH="$HOME/.local/bin:$PATH"

####
# History
####
HISTCONTROL=ignoreboth   # skip duplicates and lines starting with a space
shopt -s histappend
HISTSIZE=1000
HISTFILESIZE=2000

####
# Shell behaviour
####
shopt -s checkwinsize

# Up/down search history for lines starting with what's typed
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'

# Uncomment for vi keybindings on the command line
# set -o vi

[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

####
# Environment
####
export VISUAL=nvim
export EDITOR="$VISUAL"
export RIPGREP_CONFIG_PATH=~/.rgrc

####
# Aliases
####
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto --hyperlink=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

alias ll='eza --hyperlink -al --classify=auto'
alias la='ls -A'
alias l='ls -CF'
alias gap='git add -p'
alias fixup='git commit --amend --no-edit'
alias amend='git commit --amend'
alias vim='nvim'
alias tmux='tmux -2'

# Notify when a long-running command finishes, e.g. `sleep 10; alert`
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

[ -f ~/.bash_aliases ] && . ~/.bash_aliases

####
# Prompt
####
RED="\[\e[31m\]"
GRE="\[\e[32m\]"
YEL="\[\e[33m\]"
BLU="\[\e[34m\]"
PUR="\[\e[35m\]"
WHI="\[\e[37m\]"
NUL="\[\e[0m\]"

# Show non-zero exit-code as a red "E:{code}"
EXIT="FOO=\$?; [ ! \$FOO = 0 ] && echo -ne \"${RED}E:\$FOO${NUL}\""

export GIT_PS1_SHOWDIRTYSTATE=1
export GIT_PS1_SHOWUPSTREAM="auto"
export GIT_PS1_SHOWCOLORHINTS=1
export PS1="${GRE}\u ${WHI}\t${YEL}\$(__git_ps1 \" (%s)\") ${BLU}\h ${PUR}\w${NUL} \`$EXIT\`\n▶  "

####
# fzf
####
export FZF_DEFAULT_COMMAND='
  (git ls-files --cached --others --exclude-standard ||
   find . -path "*/\.*" -prune -o -type f -print -o -type l -print |
      sed s/^..//) 2> /dev/null'

# Key bindings and fuzzy completion
command -v fzf >/dev/null && eval "$(fzf --bash)"
