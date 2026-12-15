#!/usr/bin/env bash
# Turn all monitors on or off: dpms.sh on|off   (used by hypridle)
case "${1:-}" in
    on)  hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })' ;;
    off) hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })' ;;
    *)   echo "usage: $0 on|off" >&2; exit 2 ;;
esac
