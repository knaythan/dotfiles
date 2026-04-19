#!/usr/bin/env bash
# launch-calendar.sh — open lvsk-calendar in a centered floating Ghostty window
exec ghostty --class=tui.Calendar --title="Calendar" \
    -e lvsk-calendar
