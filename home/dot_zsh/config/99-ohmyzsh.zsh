export ZSH="$HOME/.oh-my-zsh"
plugins=(git)
# Only lazy-load nvm on machines that have it, otherwise it shadows system node
[[ -d ${NVM_DIR:-$HOME/.nvm} ]] && plugins+=(zsh-nvm-lazy-load)
# fzf: fuzzy Ctrl-R history search only (empty commands disable its Ctrl-T / Alt-C bindings)
if (( $+commands[fzf] )); then
  export FZF_CTRL_T_COMMAND= FZF_ALT_C_COMMAND=
  plugins+=(fzf)
fi
plugins+=(
    zsh-autosuggestions
    zsh-syntax-highlighting   # must be the last plugin
)
source $ZSH/oh-my-zsh.sh
