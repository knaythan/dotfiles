#!/bin/bash
# Omarchy checks gpu-screen-recorder; wf-recorder added for common setups
if pgrep -f "^gpu-screen-recorder" >/dev/null || pgrep -x wf-recorder >/dev/null; then
  echo '{"text": "󰻂", "tooltip": "Recording", "class": "active"}'
else
  echo '{"text": ""}'
fi
