#!/usr/bin/env bash
# Exit confirmation (replaces the i3-nagbar prompt on Super+Shift+E).
yes="Yes, exit Hyprland"
answer=$(hyprland-dialog \
    --title "Exit Hyprland" \
    --apptitle "Exit Hyprland?" \
    --text "Really exit? This will end your Wayland session." \
    --buttons "$yes;Cancel")
case "$answer" in
    "$yes"*) hyprctl dispatch 'hl.dsp.exit()' ;;
esac
