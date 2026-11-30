#!/bin/zsh
# Generic Godot launcher with automatic parameter detection from the filename.
# Filename examples:
# - Launch.command -> launches the game normally
# - Launch--demo.command -> launches with --demo
# - Launch--demo--fullscreen.command -> launches with --demo --fullscreen

# 1. Extract parameters from the filename
SCRIPT_NAME="${0:t:r}" # Get filename without path or extension (.command)
EXTRA_ARGS=()

# If the filename contains '--', split each segment into a '--arg' flag
if [[ "$SCRIPT_NAME" == *"--"* ]]; then
    RAW_PARAMS="${SCRIPT_NAME#*--}" # Keep everything after the first '--'
    for param in ${(s:--:)RAW_PARAMS}; do
        [[ -n "$param" ]] && EXTRA_ARGS+=("--$param")
    done
fi

# 2. Automatically move to the root of the Git repository
SCRIPT_DIR="${0:A:h}"
REPO_ROOT=$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2>/dev/null)

if [[ -z "$REPO_ROOT" ]]; then
    echo "Error: This script must be placed inside a Git repository."
    exit 1
fi
cd "$REPO_ROOT"

# 3. Fetch remote updates and list unique branches
echo "Fetching branches..."
git fetch --prune --quiet

branches=("${(@f)$(git branch -a --format='%(refname:short)' | sed 's|^origin/||' | grep -v '^HEAD$' | sort -u)}")
CURRENT_BRANCH=$(git branch --show-current)

select_branch_menu() {
    local -a options=("$@")
    local count=${#options[@]}
    local selected=1
    local key

    for (( i=1; i<=count; i++ )); do
        if [[ "${options[$i]}" == "$CURRENT_BRANCH" ]]; then
            selected=$i
            break
        fi
    done

    tput civis 2>/dev/null
    trap 'tput cnorm 2>/dev/null' EXIT INT TERM

    echo "Multiple branches detected. Use ↑/↓ then Enter:"

    while true; do
        for (( i=1; i<=count; i++ )); do
            if (( i == selected )); then
                echo -e "  \033[1;36m❯ ${options[$i]}\033[0m"
            else
                echo "    ${options[$i]}"
            fi
        done

        read -rs -k 1 key
        if [[ "$key" == $'\e' ]]; then
            read -rs -k 2 -t 0.1 key
            case "$key" in
                '[A'|'OA') (( selected = selected > 1 ? selected - 1 : count )) ;;
                '[B'|'OB') (( selected = selected < count ? selected + 1 : 1 )) ;;
            esac
        elif [[ "$key" == "" || "$key" == $'\n' ]]; then
            break
        fi

        tput cuu $count 2>/dev/null
    done

    tput cnorm 2>/dev/null
    SELECTED_BRANCH="${options[$selected]}"
}

# 4. Select and update the branch
if (( ${#branches[@]} == 0 )); then
    echo "Error: No Git branches found."
    exit 1
elif (( ${#branches[@]} == 1 )); then
    SELECTED_BRANCH="${branches[1]}"
else
    select_branch_menu "${branches[@]}"
fi

echo "\nSelected branch: $SELECTED_BRANCH"

if [[ "$SELECTED_BRANCH" != "$CURRENT_BRANCH" ]]; then
    git checkout "$SELECTED_BRANCH" || exit 1
fi

git pull --ff-only origin "$SELECTED_BRANCH"

# 5. Locate the Godot executable
GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"
if [[ ! -x "$GODOT_BIN" ]]; then
    GODOT_BIN=$(command -v godot)
fi

if [[ -z "$GODOT_BIN" ]]; then
    echo "Error: Godot executable not found."
    exit 1
fi

# 6. Import project resources (headless)
echo "Importing Godot resources..."
"$GODOT_BIN" --headless --path . --import

# 7. Launch the game with arguments extracted from the filename
if (( ${#EXTRA_ARGS[@]} > 0 )); then
    echo "Launching game with parameters: ${EXTRA_ARGS[*]}"
else
    echo "Launching game..."
fi

"$GODOT_BIN" --path . "${EXTRA_ARGS[@]}"

# 8. Close the Terminal window once the game exits
osascript -e 'tell application "Terminal" to close (every window whose frontmost is true)' &
exit 0
