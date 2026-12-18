# History
HISTFILE="$ZDOTDIR/zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY          # share history between open shells (also appends as you go)
setopt EXTENDED_HISTORY       # save timestamps and durations
setopt HIST_IGNORE_ALL_DUPS   # a repeated command replaces its older copy
setopt HIST_FIND_NO_DUPS      # don't show duplicates when searching
setopt HIST_IGNORE_SPACE      # commands starting with a space aren't saved
setopt HIST_REDUCE_BLANKS     # trim extra whitespace before saving

# Completion cache. oh-my-zsh runs compinit and rebuilds this file whenever zsh or
# oh-my-zsh changes, so a fixed name is enough (no per-version files piling up).
ZSH_COMPDUMP="$ZDOTDIR/.zcompdump"
