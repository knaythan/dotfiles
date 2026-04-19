#!/usr/bin/env bash
# Clipboard history via cliphist + rofi.
# Images display as thumbnails (no binary text). Selecting an entry pastes it.

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/cliphist-thumbs"
mkdir -p "$CACHE_DIR"

# Read all entries upfront so we can look them up by index after rofi returns
mapfile -t LINES < <(cliphist list)

# Build rofi input: images show as thumbnail icon with blank text, text shows as-is
selected_idx=$(
    for line in "${LINES[@]}"; do
        id="${line%%$'\t'*}"
        content="${line#*$'\t'}"

        if [[ "$content" == *"[[ binary data"* ]]; then
            thumb="$CACHE_DIR/${id}.png"
            if [[ ! -f "$thumb" ]]; then
                tmpfile=$(mktemp --suffix=.img)
                cliphist decode <<<"$line" > "$tmpfile" 2>/dev/null
                python3 - "$tmpfile" "$thumb" 2>/dev/null <<'PY'
import sys
from PIL import Image
try:
    img = Image.open(sys.argv[1])
    img.thumbnail((48, 48))
    img.save(sys.argv[2], "PNG")
except Exception:
    pass
PY
                rm -f "$tmpfile"
            fi
            # Parse a human-readable label from the cliphist description
            # e.g. "[[ binary data 258 KiB png 1470x980 ]]" → "PNG  1470×980  258 KiB"
            fmt=$(echo "$content"  | grep -oP '(?<=\s)(png|jpg|jpeg|gif|webp|bmp)(?=\s)' | tr '[:lower:]' '[:upper:]')
            dims=$(echo "$content" | grep -oP '\d+x\d+')
            sz=$(echo "$content"   | grep -oP '\d+(?:\.\d+)?\s*KiB')
            label="${fmt:-Image}${dims:+  ${dims/x/×}}${sz:+  $sz}"

            [[ -f "$thumb" ]] \
                && printf '%s\0icon\x1f%s\n' "$label" "$thumb" \
                || printf '%s\n' "${label:-[image]}"
        else
            printf '%s\n' "$content"
        fi
    done | rofi -dmenu -p "󰅍  Clipboard" \
        -format 'i' \
        -theme-str 'configuration { show-icons: true; } listview { columns: 1; spacing: 2px; } element { children: [element-text, element-icon]; padding: 3px 6px; } element-icon { size: 20px; } element-text { vertical-align: 0.5; }'
)

[[ -z "$selected_idx" ]] && exit 0

full_line="${LINES[$selected_idx]}"
content="${full_line#*$'\t'}"

# Restore clipboard with the correct MIME type so all apps accept it
if [[ "$content" == *"png"* && "$content" == *"binary data"* ]]; then
    cliphist decode <<<"$full_line" | wl-copy --type image/png
elif [[ "$content" == *"jp"* && "$content" == *"binary data"* ]]; then
    cliphist decode <<<"$full_line" | wl-copy --type image/jpeg
elif [[ "$content" == *"binary data"* ]]; then
    cliphist decode <<<"$full_line" | wl-copy --type image/png
else
    cliphist decode <<<"$full_line" | wl-copy
fi

# Wait for the previous window to regain focus, then paste
sleep 0.4
wtype -M ctrl v -m ctrl
