#!/bin/bash
# Arch-style update hint (Omarchy uses omarchy-update-available)
if ! command -v checkupdates >/dev/null 2>&1; then
  echo '{"text":""}'
  exit 0
fi
updates=$(checkupdates 2>/dev/null | wc -l)
updates=${updates// /}
if [ "${updates:-0}" -gt 0 ]; then
  printf '{"text":"","tooltip":"%s updates available","class":"has-updates"}\n' "$updates"
else
  echo '{"text":"","class":"hidden"}'
fi
