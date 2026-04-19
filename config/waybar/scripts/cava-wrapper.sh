#!/usr/bin/env bash
# Simple on/off: one playerctl -p spotify_player status (Playing|Paused). No metadata, no pgrep, no pick_player.
# cava.sh is unchanged. Process substitution keeps the line counter in this shell (not a pipe subshell).
set -uo pipefail

export LC_ALL=C.UTF-8

CAVA_SCRIPT="${HOME}/.config/waybar/scripts/cava.sh"

# ~0.8s between checks at typical cava FPS — cheap enough to feel instant, light enough to not lag Waybar.
CHECK_EVERY_LINES=48

gate_open() {
  case "$(playerctl -p spotify_player status 2>/dev/null)" in
    Playing|Paused) return 0 ;;
    *) return 1 ;;
  esac
}

while true; do
  if ! gate_open; then
    printf '\n'
    sleep 0.35
    continue
  fi

  line_n=0
  while IFS= read -r line; do
    line_n=$((line_n + 1))
    if ((line_n % CHECK_EVERY_LINES == 0)) && ! gate_open; then
      break
    fi
    if [[ "$line" =~ ^[[:space:]]*$ ]]; then
      printf '%s%b\n' "$line" $'\u200C'
    else
      printf '%s\n' "$line"
    fi
  done < <(sh "$CAVA_SCRIPT" 2>/dev/null)

  sleep 0.2
done
