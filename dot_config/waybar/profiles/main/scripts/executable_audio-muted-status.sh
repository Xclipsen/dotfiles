#!/bin/sh

set -eu

SINK_STATUS="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)"
SOURCE_STATUS="$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null || true)"

if printf '%s\n' "$SINK_STATUS" | grep -q '\[MUTED\]' &&
  printf '%s\n' "$SOURCE_STATUS" | grep -q '\[MUTED\]'; then
  printf '{"text":"","tooltip":"Audio: stumm (Super + ^)","class":"muted"}\n'
else
  printf '{"text":"","tooltip":"Audio: aktiv","class":"hidden"}\n'
fi
