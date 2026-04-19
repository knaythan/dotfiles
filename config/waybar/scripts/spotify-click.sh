#!/usr/bin/env bash
# Open / focus spotify_player (Ghostty + tui.SpotifyPlayer). See launch-spotify-player.sh.
set -euo pipefail

LAUNCHER="${HOME}/.config/hypr/scripts/launch-spotify-player.sh"
CLASS="tui.SpotifyPlayer"

spotify_proc_running() {
  pgrep -x spotify_player >/dev/null 2>&1 || pgrep -f '[s]potify_player' >/dev/null 2>&1
}

spotify_window_addr() {
  hyprctl clients -j 2>/dev/null | jq -r --arg c "$CLASS" '.[] | select(.class == $c) | .address' 2>/dev/null | head -1
}

# Only talk to spotify_player MPRIS — never the desktop Spotify client (avoids focusing/switching to it).
play_when_ready() {
  local _i
  for _i in $(seq 1 40); do
    playerctl -p spotify_player status >/dev/null 2>&1 && break
    sleep 0.15
  done
  playerctl -p spotify_player play 2>/dev/null || true
}

if spotify_proc_running; then
  addr=$(spotify_window_addr)
  if [[ -n "${addr:-}" ]]; then
    hyprctl dispatch focuswindow "address:${addr}" || true
  else
    "$LAUNCHER" &
  fi
else
  "$LAUNCHER" &
  play_when_ready
fi
