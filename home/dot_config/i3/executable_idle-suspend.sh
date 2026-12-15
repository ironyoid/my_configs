#!/usr/bin/env bash
# Auto-suspend i3 after a period with no input. xss-lock locks the screen
# before sleep (see the xss-lock line in ~/.config/i3/config), so the machine
# always resumes to a locked screen. Edit IDLE_MIN below to tune the timeout.
: "${IDLE_MIN:=30}"     # minutes of no keyboard/mouse input before suspending
: "${DISPLAY:=:0}"
export DISPLAY

target_ms=$(( IDLE_MIN * 60 * 1000 ))

while sleep 60; do
    idle_ms="$(xprintidle 2>/dev/null)" || continue
    [[ "$idle_ms" =~ ^[0-9]+$ ]] || continue
    if (( idle_ms >= target_ms )); then
        systemctl suspend
        sleep 120   # let resume + re-lock settle before re-arming
    fi
done
