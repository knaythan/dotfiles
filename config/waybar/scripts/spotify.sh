#!/usr/bin/env bash
# Waybar custom/spotify:  + artist — title (JSON). Click opens spotify_player (spotify-click.sh).
set -uo pipefail

# Force UTF-8 so bash ${#str} / ${str:0:N} are character-safe and jq/playerctl metadata stay valid.
# (Waybar/Hypr sometimes inherit LC_ALL=C, which uses byte counts and breaks non-Latin text.)
export LC_ALL=C.UTF-8
export LANG=C.UTF-8

# Icon: Nerd Font. Track line: same + broad fallbacks so Pango can shape non-Latin metadata.
FF_ICON='JetBrainsMono Nerd Font'
FF_TEXT='JetBrainsMono Nerd Font, Noto Sans CJK SC, Noto Sans CJK TC, Noto Sans CJK JP, Noto Sans CJK KR, Source Han Sans SC, Source Han Sans TC, Source Han Sans, Noto Sans Arabic, Noto Sans Hebrew, Noto Sans Devanagari, Noto Sans Thai, Noto Sans, sans-serif'

pango_escape() {
  [[ -z "${1:-}" ]] && return 0
  printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

pick_player() {
  local p
  for p in spotify spotify_player; do
    playerctl -p "$p" status >/dev/null 2>&1 && {
      printf '%s\n' "$p"
      return 0
    }
  done
  return 1
}

PC=$(pick_player || true)

# Nerd Font  always visible; CSS class inactive dims when nothing to show / not playing.
icon_only_pango() {
  printf '%s' "<span font_family=\"${FF_ICON}\" font_size=\"17408\"></span>"
}

emit_inactive() {
  local tip=$1
  if ! command -v jq >/dev/null 2>&1; then
    printf '%s\n' '{"text":"","tooltip":"'"$tip"'","class":"inactive","markup":false}'
    exit 0
  fi
  jq -cn --arg text "$(icon_only_pango)" --arg tip "$tip" \
    '{text: $text, tooltip: $tip, class: "inactive", markup: true}'
}

if ! command -v jq >/dev/null 2>&1; then
  emit_inactive "Spotify — click to open player"
  exit 0
fi

if [[ -z "$PC" ]]; then
  emit_inactive "Spotify — click to open player"
  exit 0
fi

status=$(playerctl -p "$PC" status 2>/dev/null || true)
if [[ "$status" != "Playing" && "$status" != "Paused" ]]; then
  emit_inactive "Not playing — click to open Spotify player"
  exit 0
fi

artist=$(playerctl -p "$PC" metadata artist 2>/dev/null | tr '\n' ' ' | sed 's/[[:space:]]\+/ /g;s/^[[:space:]]*//;s/[[:space:]]*$//')
title_full=$(playerctl -p "$PC" metadata title 2>/dev/null | tr '\n' ' ' | sed 's/[[:space:]]\+/ /g;s/^[[:space:]]*//;s/[[:space:]]*$//')
# Code-point cap (not terminal display width); CJK may still look wide in the bar.
TITLE_BAR_MAX=44
title="$title_full"
if ((${#title} > TITLE_BAR_MAX)); then
  title="${title:0:TITLE_BAR_MAX}"$'\u2026'
fi

text="<span font_family=\"${FF_ICON}\" font_size=\"17408\"></span>"$'\u2002'"<span rise=\"1536\" font_family=\"${FF_TEXT}\"> "
[[ -n "$artist" ]] && text+="$(pango_escape "$artist") — "
text+="$(pango_escape "$title")"
text+="</span>"

if [[ "$status" == "Paused" ]]; then
  cls="paused"
else
  cls="playing"
fi

tip="${artist:+$artist — }${title_full}"

jq -cn --arg text "$text" --arg tip "$tip" --arg class "$cls" \
  '{text: $text, tooltip: $tip, class: $class, markup: true}'
