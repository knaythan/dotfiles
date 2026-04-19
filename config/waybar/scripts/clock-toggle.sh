#!/usr/bin/env bash
# Flip waybar clock between time and date (custom/clock.sh reads the state file).
set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_FILE="$STATE_DIR/waybar-clock-mode"
mkdir -p "$STATE_DIR"

cur=time
if [[ -f "$STATE_FILE" ]]; then
  cur=$(tr -d '\n' <"$STATE_FILE")
fi
if [[ "$cur" == date ]]; then
  printf '%s' time >"$STATE_FILE"
else
  printf '%s' date >"$STATE_FILE"
fi
