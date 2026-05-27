#!/bin/bash

set -euo pipefail

STATE_FILE="$HOME/.local/state/omarchy/idle-disabled"

if [[ -f "$STATE_FILE" ]]; then
  echo '{"text": "󱫖", "tooltip": "Idle lock disabled", "class": "active"}'
elif pgrep -x hypridle >/dev/null; then
  echo '{"text": ""}'
else
  echo '{"text": "󱫖", "tooltip": "Idle lock unavailable", "class": "active"}'
fi
