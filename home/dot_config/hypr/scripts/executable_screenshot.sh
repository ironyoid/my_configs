#!/usr/bin/env bash
# Screenshots into ~/Pictures, named like the old maim binds ("$(date).jpg").
#   screenshot.sh full    - everything            (Print)
#   screenshot.sh region  - select with the mouse (Super+Print)
#   screenshot.sh window  - the focused window    (Super+Shift+Print)
set -euo pipefail

file="$HOME/Pictures/$(date).jpg"
mkdir -p "$HOME/Pictures"

case "${1:-full}" in
    full)
        grim -t jpeg "$file"
        ;;
    region)
        area=$(slurp) || exit 0 # Escape cancels
        grim -t jpeg -g "$area" "$file"
        ;;
    window)
        area=$(hyprctl -j activewindow | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
        grim -t jpeg -g "$area" "$file"
        ;;
    *)
        echo "usage: $0 full|region|window" >&2
        exit 2
        ;;
esac
