#!/usr/bin/env bash
# tui-focus-tile.sh
# Watches Hyprland IPC (socket2) for two events:
#   openwindow  → warp cursor to center of focused monitor
#   activewindow → close any TUI launcher that lost focus
# Run via exec-once in hyprland.conf.

sig="${HYPRLAND_INSTANCE_SIGNATURE:?not running under Hyprland}"
sock="${XDG_RUNTIME_DIR}/hypr/${sig}/.socket2.sock"

[[ -S "$sock" ]] || exit 0

# tui.SpotifyPlayer omitted: it tiles and should stay open when focus moves away.
TUI_CLASSES="tui.Wiremix tui.Nmtui tui.Bluetui tui.Calendar"

warp_cursor_to_center() {
    python3 << 'EOF'
import subprocess, json
try:
    monitors = json.loads(subprocess.check_output(["hyprctl", "monitors", "-j"], stderr=subprocess.DEVNULL))
except Exception:
    raise SystemExit
for m in monitors:
    if m.get("focused"):
        cx = m["x"] + m["width"]  // 2
        cy = m["y"] + m["height"] // 2
        subprocess.run(["hyprctl", "dispatch", "movecursor", str(cx), str(cy)], stderr=subprocess.DEVNULL)
        break
EOF
}

close_unfocused_tuis() {
    python3 << 'EOF'
import subprocess, json

TUI_CLASSES = {"tui.Wiremix", "tui.Nmtui", "tui.Bluetui", "tui.Calendar"}

try:
    active_addr = json.loads(
        subprocess.check_output(["hyprctl", "activewindow", "-j"], stderr=subprocess.DEVNULL)
    ).get("address", "")
    clients = json.loads(
        subprocess.check_output(["hyprctl", "clients", "-j"], stderr=subprocess.DEVNULL)
    )
except Exception:
    raise SystemExit

for c in clients:
    if c.get("class") in TUI_CLASSES and c.get("address") != active_addr:
        subprocess.run(
            ["hyprctl", "dispatch", "closewindow", f"address:{c['address']}"],
            stderr=subprocess.DEVNULL,
        )
EOF
}

socat -U - "UNIX-CONNECT:${sock}" | while IFS= read -r line; do
    # openwindow>>addr,workspace,class,title
    if [[ "$line" == openwindow* ]]; then
        class="${line#*>>}"   # addr,workspace,class,title
        class="${class#*,}"   # workspace,class,title
        class="${class#*,}"   # class,title
        class="${class%%,*}"  # class
        for tui in $TUI_CLASSES; do
            [[ "$class" == "$tui" ]] && warp_cursor_to_center && break
        done
    elif [[ "$line" == activewindow* ]]; then
        close_unfocused_tuis
    fi
done
