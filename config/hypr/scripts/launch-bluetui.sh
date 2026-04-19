#!/bin/sh
# bluetui is a TUI and needs a terminal. It also needs BlueZ (org.bluez) on D-Bus.
rfkill unblock bluetooth 2>/dev/null

if ! command -v bluetoothctl >/dev/null 2>&1; then
  msg="Install bluez and bluez-utils, then: sudo systemctl enable --now bluetooth"
  command -v notify-send >/dev/null 2>&1 && notify-send -a Waybar "Bluetooth" "$msg"
  exec ghostty --class=tui.Bluetui -e sh -c "printf '%s\n\n%s\n\nPress Enter to close.\n' 'bluetoothctl not found.' '$msg'; read -r _"
  exit 1
fi

if ! bluetoothctl show >/dev/null 2>&1; then
  command -v notify-send >/dev/null 2>&1 && \
    notify-send -a Waybar "Bluetooth" "Starting BlueZ often fixes this: sudo systemctl start bluetooth"
fi

exec ghostty --class=tui.Bluetui -e sh -c 'bluetui; ec=$?; if [ "$ec" -ne 0 ]; then printf "\nbluetui failed (exit %s).\nIf you saw org.bluez / D-Bus: sudo systemctl enable --now bluetooth\n\nPress Enter to close.\n" "$ec"; read -r _; fi; exit "$ec"'
