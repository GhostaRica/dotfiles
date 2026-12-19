# Auto-activate the nearest .venv (here or in a parent folder) when you cd into a project,
# and deactivate it when you leave. A venv you activated yourself is never touched.
_auto_venv() {
  local dir=$PWD venv=
  while [[ $dir != / && ! -f $dir/.venv/bin/activate ]]; do dir=${dir:h}; done
  [[ -f $dir/.venv/bin/activate ]] && venv=$dir/.venv

  if [[ -n $venv ]]; then
    [[ $VIRTUAL_ENV == $venv ]] && return
    [[ -n $VIRTUAL_ENV && $VIRTUAL_ENV != $_AUTO_VENV ]] && return   # manually activated
    source "$venv/bin/activate" && typeset -g _AUTO_VENV=$venv
  elif [[ -n $_AUTO_VENV && $VIRTUAL_ENV == $_AUTO_VENV ]]; then
    deactivate
    unset _AUTO_VENV
  fi
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _auto_venv
_auto_venv   # also when a new shell starts inside a project
