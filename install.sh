#!/usr/bin/env bash

# --- Defaults ---
STEERING_DIR="$HOME/.kiro/steering"
BIN_DIR="$HOME/.bin"
RC_DIR="$HOME/.rc.d"
WS_DEFAULT="$HOME/src"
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
    COMP_SRC="./zsh_completion.zsh"
else
    SHELL_RC="$HOME/.bashrc"
    COMP_SRC="./bash_completion.bash"
fi

echo "🛠️  Installing mkwork toolchain..."

# --- 1. Directories ---
mkdir -p "$STEERING_DIR" "$BIN_DIR"

# --- 2. Install Scripts ---
for SCRIPT in "mkwork" "rmwork"; do
    TARGET_BIN="$BIN_DIR/$SCRIPT"
    if [ -f "$TARGET_BIN" ] && [ "$FORCE" = false ]; then
        echo "⏭️  $TARGET_BIN exists. Skipping."
    elif [ -f "./$SCRIPT" ]; then
        cp "./$SCRIPT" "$TARGET_BIN" && chmod +x "$TARGET_BIN"
        echo "✅ Installed $SCRIPT to $BIN_DIR"
    fi
done

# --- 3. Install Steering Doc ---
TARGET_STEERING="$STEERING_DIR/GIT_WORKFLOW.md"
if [ -f "$TARGET_STEERING" ] && [ "$FORCE" = false ]; then
    echo "⏭️  $TARGET_STEERING exists. Skipping."
elif [ -f "./WORKFLOW.md" ]; then
    cp "./WORKFLOW.md" "$TARGET_STEERING"
    echo "✅ Installed Kiro steering to $STEERING_DIR"
fi

# --- 4. Install Completion ---
if [ ! -f "$COMP_SRC" ]; then
    echo "⚠️  Warning: $COMP_SRC not found. Completion will not be installed."
else
    if [ -d "$RC_DIR" ]; then
        COMP_FILE="$RC_DIR/mkwork-completion"
        if [ -f "$COMP_FILE" ] && [ "$FORCE" = false ]; then
            echo "⏭️  $COMP_FILE exists. Skipping."
        else
            cp "$COMP_SRC" "$COMP_FILE"
            echo "✅ Created $COMP_FILE (Assume your $SHELL_RC sources this directory)."
        fi
    else
        echo "📂 $RC_DIR not found. Appending to $SHELL_RC..."
        if grep -q "mkwork_${CURRENT_SHELL}_completion" "$SHELL_RC"; then
            echo "⏭️  Completion logic already in $SHELL_RC. Skipping."
        else
            echo "" >> "$SHELL_RC"
            cat "$COMP_SRC" >> "$SHELL_RC"
            echo "✅ Appended completion logic to $SHELL_RC"
        fi
    fi
fi

# --- 5. Status Nudges ---
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo -e "\n📍 Note: $BIN_DIR is not in your PATH. Suggest adding it manually."
fi

if [ -z "$WORKSPACE_ROOT" ]; then
    echo -e "\n📍 Note: WORKSPACE_ROOT is unset. Defaults to: $WS_DEFAULT"
    echo "   To override, add this to $SHELL_RC:"
    echo "   export WORKSPACE_ROOT=\"/your/path\""
fi

echo -e "\n🎉 Done."
