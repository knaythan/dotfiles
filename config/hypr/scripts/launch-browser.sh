#!/usr/bin/env bash
# Launches Brave (or fallback Chromium-family). Theme flags: ~/.config/brave-flags.conf
# (written by apply-theme.sh from each theme’s browser.flags). Do not duplicate flags here.
set -euo pipefail

PREF_FILE="${HOME}/.config/hypr/browser.pref"

resolve_browser_bin() {
  local -a try=()
  local p x b
  if [[ -f "$PREF_FILE" ]]; then
    IFS= read -r p <"$PREF_FILE" || true
    p="${p%%#*}"
    p="${p#"${p%%[![:space:]]*}"}"
    p="${p%"${p##*[![:space:]]}"}"
    [[ -n "$p" ]] && try+=("$p")
  fi
  try+=(brave brave-browser google-chrome-stable google-chrome chromium)

  for x in "${try[@]}"; do
    [[ -z "$x" ]] && continue
    if [[ "$x" == */* ]]; then
      [[ -x "$x" ]] && { printf '%s\n' "$x"; return 0; }
    else
      b=$(command -v "$x" 2>/dev/null) || true
      [[ -n "$b" ]] && { printf '%s\n' "$b"; return 0; }
    fi
  done
  printf '%s\n' /usr/bin/brave
}

BROWSER_BIN=$(resolve_browser_bin)
exec "$BROWSER_BIN" "$@"
