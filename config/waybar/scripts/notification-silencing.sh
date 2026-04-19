#!/bin/bash
# From Omarchy; requires mako + makoctl for DnD mode
if ! command -v makoctl >/dev/null 2>&1; then
  echo '{"text": ""}'
  exit 0
fi
if makoctl mode 2>/dev/null | grep -q 'do-not-disturb'; then
  echo '{"text": "󰂛", "tooltip": "Notifications silenced", "class": "active"}'
else
  echo '{"text": ""}'
fi
