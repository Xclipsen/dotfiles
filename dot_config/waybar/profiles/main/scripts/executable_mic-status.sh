#!/bin/sh

STATUS="$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)"

if echo "$STATUS" | grep -q MUTED; then
  printf '{"text":"󰍬","tooltip":"Mikrofon: stumm","class":"muted"}\n'
else
  printf '{"text":"󰍬","tooltip":"Mikrofon: aktiv","class":"unmuted"}\n'
fi
