#!/usr/bin/env bash
# brightnessctl -m → Waybar JSON. Prefers DDC display ddcci17; falls back to default backlight.
# Icons: U+F00DE / F00DF (5/6); >75% uses 󰃠 U+F00E0.

set -euo pipefail

command -v jq >/dev/null 2>&1 || exit 0

line=
if brightnessctl -d ddcci17 get >/dev/null 2>&1; then
  line=$(brightnessctl -m -d ddcci17 2>/dev/null) || true
fi
if [[ -z "$line" ]]; then
  line=$(brightnessctl -m 2>/dev/null) || true
fi
[[ -z "$line" ]] && exit 0

pct=$(printf '%s' "$line" | awk -F',' '{ gsub(/%/,"",$4); print $4 }')
[[ -z "$pct" ]] && exit 0
[[ "$pct" =~ ^[0-9]+(\.[0-9]+)?$ ]] || exit 0

pct=$(awk -v p="$pct" 'BEGIN { r = int(p + 0.5); if (r < 0) r = 0; if (r > 100) r = 100; print r }')

if ((pct <= 25)); then
  icon=$'\U000f00de' # brightness-5
elif ((pct <= 75)); then
  icon=$'\U000f00df' # brightness-6
else
  icon=$'\U000f00e0' # 󰃠 (full brightness)
fi

# Match pulseaudio spacing: two NBSP; no % in the bar (tooltip still has %)
nbsp=$'\u00a0\u00a0'
text="${icon}${nbsp}${pct}"
printf -v tip 'Brightness %s%%' "$pct"

jq -cn --arg text "$text" --arg tip "$tip" \
  '{text: $text, tooltip: $tip, class: "brightness-ddcci"}'
