#!/usr/bin/env bash
# When DP-3 is connected, turn off the laptop panel (eDP-1). Re-enable when unplugged.
# Requires: socat. Listens on Hyprland socket2 — see https://wiki.hyprland.org/IPC/

EXT="DP-3"
INT="eDP-1"

apply_layout() {
  if hyprctl monitors 2>/dev/null | grep -q "^Monitor ${EXT} "; then
    hyprctl keyword monitor "${INT},disable" >/dev/null 2>&1
  else
    hyprctl keyword monitor "${INT},preferred,auto,auto" >/dev/null 2>&1
  fi
}

apply_layout

sig="${HYPRLAND_INSTANCE_SIGNATURE:?not running under Hyprland}"
sock="${XDG_RUNTIME_DIR}/hypr/${sig}/.socket2.sock"

[[ -S "$sock" ]] || exit 0

socat -U - "UNIX-CONNECT:${sock}" | while IFS= read -r line; do
  case "$line" in
    monitoradded*|monitorremoved*)
      sleep 0.35
      apply_layout
      ;;
  esac
done
