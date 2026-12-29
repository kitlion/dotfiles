# Debian/Ubuntu ship bat and fd under other names
(( ! $+commands[bat] && $+commands[batcat] )) && alias bat='batcat'
(( ! $+commands[fd] && $+commands[fdfind] )) && alias fd='fdfind'

# zoxide: `z foo` jumps to a visited directory, `zi foo` picks one with fzf
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
