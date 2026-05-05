# mkwork Zsh completion
_mkwork_zsh_completion() {
    local ws_root="${WORKSPACE_ROOT:-$HOME/workspace}"
    local -a branches repos
    
    if (( CURRENT == 2 )); then
        [[ -d "$ws_root/worktrees" ]] && branches=($(ls -1 "$ws_root/worktrees" 2>/dev/null))
        _describe 'active features' branches
    elif (( CURRENT > 2 )); then
        [[ -d "$ws_root/master" ]] && repos=($(ls -1 "$ws_root/master" 2>/dev/null))
        _describe 'repositories' repos
    fi
}
compdef _mkwork_zsh_completion mkwork

_rmwork_zsh_completion() {
    local ws_root="${WORKSPACE_ROOT:-$HOME/workspace}"
    local -a branches
    if [[ -d "$ws_root/worktrees" ]]; then
        branches=($(ls -1 "$ws_root/worktrees" 2>/dev/null))
        _describe 'active worktrees' branches
    fi
}
compdef _rmwork_zsh_completion rmwork
