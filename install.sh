#!/usr/bin/env bash

# --- Defaults ---
STEERING_DIR="$HOME/.kiro/steering"
BIN_DIR="$HOME/.bin"
RC_DIR="$HOME/.rc.d"
FORCE=false

usage() {
    echo "Usage: $0 [-s steering_dir] [-b bin_dir] [-r rc_dir] [-f] [-h]"
    echo "  -s    Kiro steering directory (default: $STEERING_DIR)"
    echo "  -b    Binary directory for mkwork (default: $BIN_DIR)"
    echo "  -r    Directory for sourced shell configs (default: $RC_DIR)"
    echo "  -f    Force: Overwrite existing files"
    echo "  -h    Show this help message"
    exit 1
}

while getopts "s:b:r:fh" opt; do
    case "$opt" in
        s) STEERING_DIR=$OPTARG ;;
        b) BIN_DIR=$OPTARG ;;
        r) RC_DIR=$OPTARG ;;
        f) FORCE=true ;;
        h) usage ;;
        *) usage ;;
    esac
done

# --- Detect Shell ---
CURRENT_SHELL=$(basename "$SHELL")
if [ "$CURRENT_SHELL" = "zsh" ]; then
    SHELL_RC="$HOME/.zshrc"
elif [ "$CURRENT_SHELL" = "bash" ]; then
    SHELL_RC="$HOME/.bashrc"
else
    SHELL_RC="$HOME/.bashrc"
fi

echo "🛠️  Installing mkwork toolchain..."

# --- 1. Directories ---
# We only create RC_DIR if it was explicitly passed or we are using the default
mkdir -p "$STEERING_DIR" "$BIN_DIR"

# --- 2. Install Scripts ---
for SCRIPT in "mkwork" "rmwork"; do
    TARGET_BIN="$BIN_DIR/$SCRIPT"
    if [ -f "$TARGET_BIN" ] && [ "$FORCE" = false ]; then
        echo "⏭️  $TARGET_BIN exists. Skipping."
    else
        if [ -f "./$SCRIPT" ]; then
            cp "./$SCRIPT" "$TARGET_BIN" && chmod +x "$TARGET_BIN"
            echo "✅ Installed $SCRIPT to $BIN_DIR"
        fi
    fi
done

# --- 3. Install Steering Doc ---
TARGET_STEERING="$STEERING_DIR/GIT_WORKFLOW.md"
if [ -f "$TARGET_STEERING" ] && [ "$FORCE" = false ]; then
    echo "⏭️  $TARGET_STEERING exists. Skipping."
else
    cp "./WORKFLOW.md" "$TARGET_STEERING"
    echo "✅ Installed Kiro steering to $STEERING_DIR"
fi

# --- 4. Completion Logic ---
# Generate the code block based on shell
if [ "$CURRENT_SHELL" = "zsh" ]; then
    COMP_LOGIC=$(cat <<EOF
# mkwork Zsh completion
_mkwork_zsh_completion() {
    local -a branches repos
    local ws_root="\${WORKSPACE_ROOT:-\$HOME/workspace}"
    if (( CURRENT == 2 )); then
        [[ -d "\$ws_root/worktrees" ]] && branches=(\$(ls -1 "\$ws_root/worktrees" 2>/dev/null))
        _describe 'active features' branches
    elif (( CURRENT > 2 )); then
        [[ -d "\$ws_root/master" ]] && repos=(\$(ls -1 "\$ws_root/master" 2>/dev/null))
        _describe 'repositories' repos
    fi
}
compdef _mkwork_zsh_completion mkwork
EOF
)
else
    COMP_LOGIC=$(cat <<EOF
# mkwork Bash completion
_mkwork_bash_completion() {
    local cur ws_root master_dir worktree_dir
    ws_root="\${WORKSPACE_ROOT:-\$HOME/workspace}"
    master_dir="\$ws_root/master"
    worktree_dir="\$ws_root/worktrees"
    COMPREPLY=()
    cur="\${COMP_WORDS[COMP_CWORD]}"
    if [[ "\$COMP_CWORD" -eq 1 ]]; then
        [[ -d "\$worktree_dir" ]] && COMPREPLY=( \$(compgen -W "\$(ls -1 "\$worktree_dir")" -- "\$cur") )
    elif [[ "\$COMP_CWORD" -ge 2 ]]; then
        [[ -d "\$master_dir" ]] && COMPREPLY=( \$(compgen -W "\$(ls -1 "\$master_dir")" -- "\$cur") )
    fi
}
complete -F _mkwork_bash_completion mkwork
EOF
)
fi

# --- 5. Write Completion to Correct Location ---
if [ -d "$RC_DIR" ]; then
    COMP_FILE="$RC_DIR/mkwork-completion"
    if [ -f "$COMP_FILE" ] && [ "$FORCE" = false ]; then
        echo "⏭️  $COMP_FILE exists. Skipping."
    else
        echo "$COMP_LOGIC" > "$COMP_FILE"
        echo "✅ Created $COMP_FILE (Assuming your $SHELL_RC sources this directory)."
    fi
else
    echo "📂 $RC_DIR not found. Falling back to modifying $SHELL_RC..."
    if grep -q "_mkwork_${CURRENT_SHELL}_completion" "$SHELL_RC"; then
        echo "⏭️  Completion logic already in $SHELL_RC. Skipping."
    else
        echo -e "\n$COMP_LOGIC" >> "$SHELL_RC"
        echo "✅ Appended completion logic to $SHELL_RC"
    fi
fi

# --- 6. PATH Check ---
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo -e "\n💡 Note: $BIN_DIR is not in your PATH. You may want to add it manually:"
    echo "   export PATH=\"\$PATH:$BIN_DIR\""
fi

echo -e "\n🎉 Done."
