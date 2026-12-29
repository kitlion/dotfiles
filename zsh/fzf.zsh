# fzf: Ctrl+R history, Ctrl+T files, Alt+C cd, **<Tab> completion
[[ -d ~/.fzf/bin && ${path[(Ie)$HOME/.fzf/bin]} -eq 0 ]] && path+=(~/.fzf/bin)

# Key bindings only make sense at a prompt, so skip `zsh -ic "cmd"`
if [[ -o zle && -z $ZSH_EXECUTION_STRING ]] && (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:---height=40% --layout=reverse --border}"
    # `fzf --zsh` needs fzf 0.48+; older distro packages are skipped
    _fzf_init="$(fzf --zsh 2>/dev/null)" && source <(print -r -- "$_fzf_init")
    unset _fzf_init
fi
