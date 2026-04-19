#!/bin/bash
# From Omarchy default/waybar/indicators/idle.sh (visual only)
if ! command -v hypridle >/dev/null 2>&1; then
  echo '{"text": ""}'
  exit 0
fi
if pgrep -x hypridle >/dev/null; then
  echo '{"text": ""}'
else
  echo '{"text": "󱫖", "tooltip": "Idle lock disabled", "class": "active"}'
fi
