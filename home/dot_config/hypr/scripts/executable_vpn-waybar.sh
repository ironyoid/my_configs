#!/usr/bin/env bash
config=$1
label=$2
status=$("$HOME/.config/polybar/vpn_status.sh" --status-only "$config" 2>/dev/null | head -n1)
[[ $status == up ]] || status=down
printf '{"text":"%s","class":"%s","tooltip":"%s VPN: %s"}\n' "$label" "$status" "$label" "$status"
