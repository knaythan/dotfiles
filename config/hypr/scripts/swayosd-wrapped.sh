#!/usr/bin/env bash
# swayosd-client on the focused Hyprland monitor (falls back to all monitors).
set -euo pipefail
mon=""
if command -v jq >/dev/null 2>&1; then
  mon=$(hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused == true).name' | head -n1) || true
fi
if [[ -n "${mon:-}" && "$mon" != "null" ]]; then
  exec swayosd-client --monitor "$mon" "$@"
else
  exec swayosd-client "$@"
fi
