#!/usr/bin/env bash
# Waybar custom/clock: line1 = label, line2 = tooltip (i3blocks-style). Mode: time | date (see clock-toggle.sh).
set -euo pipefail

export LC_TIME="${LC_TIME:-C.UTF-8}"

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_FILE="$STATE_DIR/waybar-clock-mode"
mkdir -p "$STATE_DIR"

mode=
if [[ -f "$STATE_FILE" ]]; then
  mode=$(tr -d '\n' <"$STATE_FILE")
fi
[[ -z "$mode" || "$mode" == time ]] && mode=time

tip=$(date '+%I:%M %p · %A, %B %d, %Y')

if [[ "$mode" == date ]]; then
  printf '%s\n' "$(date '+%A, %b %d')"
else
  printf '%s\n' "$(date '+%I:%M %p')"
fi
printf '%s\n' "$tip"
