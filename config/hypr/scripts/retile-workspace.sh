#!/usr/bin/env bash
# retile-workspace.sh — Rebuild the dwindle tree on the *active* workspace.
# Hyprland has no single "retile" dispatcher; staging tiled windows on a throwaway
# workspace and moving them back forces a fresh BSP layout (order: top-left first).
#
# After moving windows back, pseudotiled clients keep their pseudo size (common with
# Chromium/Brave). We dispatch `pseudo` only when a small heuristic says the window
# is likely pseudotiled, so equal-height stacks in one column are not toggled wrong.
#
# Usage: retile-workspace.sh [--dry-run] [--all]
#   --dry-run  Print addresses that would be moved, then exit.
#   --all      Tile floating windows on this workspace first (togglefloating), then retile.

set -euo pipefail

: "${HYPRLAND_INSTANCE_SIGNATURE:?not running under Hyprland}"

TEMP_WS=9999
DRY_RUN=false
INCLUDE_FLOAT=false

for arg in "$@"; do
	case "$arg" in
	--dry-run) DRY_RUN=true ;;
	--all) INCLUDE_FLOAT=true ;;
	-h | --help)
		sed -n '2,14p' "$0"
		exit 0
		;;
	esac
done

command -v jq >/dev/null || {
	echo "retile-workspace.sh: jq is required" >&2
	exit 1
}
command -v python3 >/dev/null || {
	echo "retile-workspace.sh: python3 is required" >&2
	exit 1
}

active_id=$(hyprctl -j activeworkspace | jq '.id')
prior_focus=$(hyprctl -j activewindow | jq -r '.address // empty')

if $INCLUDE_FLOAT && ! $DRY_RUN; then
	readarray -t float_addrs < <(
		hyprctl -j clients | jq -r --argjson ws "$active_id" '
			[.[] | select(
				.workspace.id == $ws
				and .mapped == true
				and .hidden == false
				and .floating == true
			)] | .[].address'
	)
	for addr in "${float_addrs[@]:-}"; do
		hyprctl dispatch togglefloating "address:${addr}" >/dev/null || true
	done
fi

readarray -t addrs < <(
	hyprctl -j clients | jq -r --argjson ws "$active_id" '
		[.[] | select(
			.workspace.id == $ws
			and .mapped == true
			and .hidden == false
			and .floating == false
			and (.fullscreen | type == "number")
			and .fullscreen == 0
		)] | sort_by(.at[0], .at[1]) | .[].address'
)

((${#addrs[@]})) || exit 0

if $DRY_RUN; then
	printf '%s\n' "${addrs[@]}"
	exit 0
fi

for addr in "${addrs[@]}"; do
	hyprctl dispatch movetoworkspacesilent "${TEMP_WS},address:${addr}" >/dev/null || true
done

for addr in "${addrs[@]}"; do
	hyprctl dispatch movetoworkspacesilent "${active_id},address:${addr}" >/dev/null || true
done

# Clear pseudotile where likely (shuffle preserves pseudo; settiled only affects floating).
export RETILE_ACTIVE_WS="$active_id"
hyprctl -j clients | python3 -c '
import json, os, subprocess, sys

active_id = int(os.environ["RETILE_ACTIVE_WS"])
data = json.load(sys.stdin)


def is_tiled(c):
    if c.get("workspace", {}).get("id") != active_id:
        return False
    if not c.get("mapped") or c.get("hidden"):
        return False
    if c.get("floating"):
        return False
    fs = c.get("fullscreen", 0)
    return isinstance(fs, (int, float)) and fs == 0


tiled = [c for c in data if is_tiled(c)]
if not tiled:
    sys.exit(0)

global_max_h = max(c["size"][1] for c in tiled)
band = 200

for w in tiled:
    cx = w["at"][0] + w["size"][0] // 2
    h = w["size"][1]
    same_h_neighbor = False
    for v in tiled:
        if v["address"] == w["address"]:
            continue
        cxv = v["at"][0] + v["size"][0] // 2
        if abs(cx - cxv) < band and abs(v["size"][1] - h) < 40:
            same_h_neighbor = True
            break
    if h < global_max_h * 0.85 and not same_h_neighbor:
        a = w["address"]
        subprocess.run(
            ["hyprctl", "dispatch", "pseudo", "address:" + a],
            capture_output=True,
        )
'

# Restore keyboard focus (shuffle leaves none of the moved windows focused).
if [[ -n "$prior_focus" ]] &&
	hyprctl -j clients | jq -e --arg a "$prior_focus" '.[] | select(.address == $a)' >/dev/null 2>&1; then
	hyprctl dispatch focuswindow "address:${prior_focus}" >/dev/null || true
else
	# Fall back: lowest focusHistoryID on this workspace tends to match last focus among moved set.
	addrs_json=$(printf '%s\n' "${addrs[@]}" | jq -R . | jq -s .)
	fb=$(
		hyprctl -j clients | jq -r --argjson ws "$active_id" --argjson addrs "$addrs_json" '
			[.[] | select(.workspace.id == $ws) | select(.address as $a | $addrs | index($a) != null)]
			| min_by(.focusHistoryID).address // empty
		'
	)
	if [[ -n "$fb" ]]; then
		hyprctl dispatch focuswindow "address:${fb}" >/dev/null || true
	elif ((${#addrs[@]})); then
		hyprctl dispatch focuswindow "address:${addrs[0]}" >/dev/null || true
	fi
fi

unset RETILE_ACTIVE_WS
