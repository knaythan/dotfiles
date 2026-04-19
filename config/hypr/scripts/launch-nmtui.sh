#!/bin/sh
# NetworkManager text UI (nmtui). Keeps Wi‑Fi radio unblocked if rfkill had soft-blocked it.
rfkill unblock wifi 2>/dev/null
exec ghostty --class=tui.Nmtui -e nmtui
