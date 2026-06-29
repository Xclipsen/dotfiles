#!/bin/bash

if pgrep -f "^gpu-screen-recorder" >/dev/null; then
  echo '{"text": "●", "tooltip": "Replay on\nL: Save clip\nR: Stop", "class": "active"}'
else
  echo '{"text": "○", "tooltip": "Replay off\nL: Start", "class": "inactive"}'
fi
