HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

setopt NO_BG_NICE # don't nice background tasks
setopt NO_HUP
setopt NO_LIST_BEEP
setopt LOCAL_OPTIONS # allow functions to have local options
setopt LOCAL_TRAPS # allow functions to have local traps
setopt HIST_VERIFY
setopt SHARE_HISTORY # share history between sessions ???
setopt EXTENDED_HISTORY # add timestamps to history
setopt CORRECT
setopt COMPLETE_IN_WORD
setopt IGNORE_EOF

setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS

# Each new editing session starts in main, which Vi mode links to viins.
bindkey -v
KEYTIMEOUT=2 # 20 ms to distinguish Escape from a terminal key sequence.

# Allow backspace across the point where insert mode was entered.
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey -M viins '^R' history-incremental-pattern-search-backward

# Terminals can send a modified arrow or an Escape-prefixed b/f.
bindkey -M viins $'\e[1;3D' backward-word
bindkey -M viins $'\e[1;3C' forward-word
bindkey -M viins $'\eb' backward-word
bindkey -M viins $'\ef' forward-word
