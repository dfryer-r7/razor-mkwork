# mkwork Bash completion
_mkwork_bash_completion() {
    local cur prev ws_root master_dir worktree_dir
    ws_root="${WORKSPACE_ROOT:-$HOME/workspace}"
    master_dir="$ws_root/master"
    worktree_dir="$ws_root/worktrees"
    
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    
    if [[ "$COMP_CWORD" -eq 1 ]]; then
        # Complete existing feature branches
        if [[ -d "$worktree_dir" ]]; then
            COMPREPLY=( $(compgen -W "$(ls -1 "$worktree_dir")" -- "$cur") )
        fi
    elif [[ "$COMP_CWORD" -ge 2 ]]; then
        # Complete repo names from master
        if [[ -d "$master_dir" ]]; then
            COMPREPLY=( $(compgen -W "$(ls -1 "$master_dir")" -- "$cur") )
        fi
    fi
}
complete -F _mkwork_bash_completion mkwork

_rmwork_bash_completion() {
    local cur ws_root worktree_dir
    ws_root="${WORKSPACE_ROOT:-$HOME/workspace}"
    worktree_dir="$ws_root/worktrees"
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    if [[ -d "$worktree_dir" ]]; then
        COMPREPLY=( $(compgen -W "$(ls -1 "$worktree_dir")" -- "$cur") )
    fi
}
complete -F _rmwork_bash_completion rmwork
