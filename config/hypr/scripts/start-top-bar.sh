#!/usr/bin/env bash
# Start Waybar (reload wrapper handles process lifecycle).
set -euo pipefail

RELOAD_WAYBAR="${XDG_CONFIG_HOME:-$HOME/.config}/waybar/scripts/reload-waybar.sh"

killall qs 2>/dev/null || true
killall quickshell 2>/dev/null || true
pkill -f '[q]uickshell' 2>/dev/null || true
sleep 0.2

if [[ -x "$RELOAD_WAYBAR" ]]; then
  bash "$RELOAD_WAYBAR"
else
  killall waybar 2>/dev/null || true
  sleep 0.3
  hyprctl dispatch exec waybar || true
fi
