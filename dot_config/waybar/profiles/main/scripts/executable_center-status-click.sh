#!/usr/bin/env bash

set -euo pipefail

status_file="${XDG_CACHE_HOME:-$HOME/.cache}/yazi-upload-discord/status.json"
cancel_script="$HOME/bin/yazi-upload-discord-cancel.sh"
cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/waybar"
clock_mode_file="$cache_dir/center-status-mode"
waybar_signal=13

state="$(jq -r '.state // empty' "$status_file" 2>/dev/null || true)"

if [[ "$state" == "uploading" ]]; then
    exec "$cancel_script"
fi

mkdir -p "$cache_dir"
current_mode="$(cat "$clock_mode_file" 2>/dev/null || printf 'compact')"

if [[ "$current_mode" == "full" ]]; then
    printf 'compact\n' >"$clock_mode_file"
else
    printf 'full\n' >"$clock_mode_file"
fi

pkill -RTMIN+"$waybar_signal" waybar 2>/dev/null || true
