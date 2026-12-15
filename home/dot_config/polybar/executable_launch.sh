#!/usr/bin/env bash

# Terminate already running bar instances
killall -q polybar
# Wait until the processes have been shut down
while pgrep -u $UID -x polybar >/dev/null; do sleep 0.1; done

BATTERY_WATCH="$HOME/.config/polybar/battery_watch.sh"
pkill -f "$BATTERY_WATCH" 2>/dev/null || true
[ -x "$BATTERY_WATCH" ] && "$BATTERY_WATCH" &

if type xrandr >/dev/null 2>&1; then
  for m in $(xrandr --query | awk '/ connected/ {print $1}'); do
    MONITOR=$m polybar --reload example &
  done
else
  polybar --reload example &
fi

echo "Bars launched..."
