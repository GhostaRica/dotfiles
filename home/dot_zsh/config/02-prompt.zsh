# Fish-like prompt, with the git branch when inside a repo:
#   user@host ~/project (main*+)>     * = unstaged changes, + = staged changes
autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats ' %F{magenta}(%b%u%c)%f'
zstyle ':vcs_info:git:*' actionformats ' %F{magenta}(%b|%a%u%c)%f'
add-zsh-hook precmd vcs_info

setopt PROMPT_SUBST
PROMPT='%F{cyan}%n%f@%F{white}%m %F{yellow}%~%f${vcs_info_msg_0_}> '
