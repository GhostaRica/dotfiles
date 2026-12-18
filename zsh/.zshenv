# Read by every zsh (login, interactive, scripts), so environment goes here.
export ZDOTDIR="$HOME/.zsh"

# User-local binaries (claude, pipx, etc.)
typeset -U path
path=("$HOME/.local/bin" $path)
export PATH
