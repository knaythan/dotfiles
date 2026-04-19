#!/usr/bin/env bash
# Power menu via rofi — Tokyo Night themed, closes on unfocus.

LOCK="󰌾  Lock"
SCREEN_OFF="󰍶  Turn screen off"
SUSPEND="󰒲  Suspend"
HIBERNATE="󰤄  Hibernate"
REBOOT="󰜉  Reboot"
SHUTDOWN="󰤆  Shut down"
LOGOUT="󰗽  Log out"

CHOICE=$(printf '%s\n' "$LOCK" "$SCREEN_OFF" "$SUSPEND" "$HIBERNATE" "$REBOOT" "$SHUTDOWN" "$LOGOUT" | \
    rofi -dmenu \
         -p "󰂄  Power" \
         -no-custom \
         -theme-str 'window { width: 260px; } listview { lines: 7; } inputbar { enabled: false; }')

case "$CHOICE" in
    "$LOCK")       hyprlock ;;
    "$SCREEN_OFF") bash "$(dirname "${BASH_SOURCE[0]}")/toggle-dpms.sh" ;;
    "$SUSPEND")   systemctl suspend ;;
    "$HIBERNATE") systemctl hibernate ;;
    "$REBOOT")   systemctl reboot ;;
    "$SHUTDOWN") systemctl poweroff ;;
    "$LOGOUT")   hyprctl dispatch exit ;;
esac
