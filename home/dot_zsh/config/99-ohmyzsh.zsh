export ZSH="$HOME/.oh-my-zsh"
plugins=(git)
# Only lazy-load nvm on machines that have it, otherwise it shadows system node
[[ -d ${NVM_DIR:-$HOME/.nvm} ]] && plugins+=(zsh-nvm-lazy-load)
plugins+=(
    zsh-autosuggestions
    zsh-syntax-highlighting   # must be the last plugin
)
source $ZSH/oh-my-zsh.sh
