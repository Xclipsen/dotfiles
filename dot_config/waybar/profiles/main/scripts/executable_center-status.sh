#!/usr/bin/env bash

set -euo pipefail

cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/waybar"
upload_status="${XDG_CACHE_HOME:-$HOME/.cache}/yazi-upload-discord/status.json"
weather_cache="$cache_dir/weather-center.json"
weather_script="$HOME/.config/waybar/scripts/weather.sh"
clock_mode_file="$cache_dir/center-status-mode"

mkdir -p "$cache_dir"

if [[ -s "$upload_status" ]]; then
    now="$(date +%s)"
    state="$(jq -r '.state // empty' "$upload_status" 2>/dev/null || true)"
    expires="$(jq -r '.expires // 0' "$upload_status" 2>/dev/null || printf '0')"

    if [[ "$state" == "uploading" || "$now" -le "$expires" ]]; then
        text="$(jq -r '.text // empty' "$upload_status" 2>/dev/null || true)"
        tooltip="$(jq -r '.tooltip // .text // empty' "$upload_status" 2>/dev/null || true)"
        class="$(jq -r '.class // .state // "uploading"' "$upload_status" 2>/dev/null || printf 'uploading')"
        jq -cn --arg text "$text" --arg tooltip "$tooltip" --arg class "$class" \
            '{text: $text, tooltip: $tooltip, class: $class}'
        exit 0
    fi
fi

if [[ ! -s "$weather_cache" || $(( $(date +%s) - $(stat -c %Y "$weather_cache" 2>/dev/null || printf '0') )) -gt 900 ]]; then
    "$weather_script" >"$weather_cache.tmp" 2>/dev/null && mv "$weather_cache.tmp" "$weather_cache" || rm -f "$weather_cache.tmp"
fi

weather_text="$(jq -r '.text // ""' "$weather_cache" 2>/dev/null || true)"
weather_tooltip="$(jq -r '.tooltip // "Weather data unavailable"' "$weather_cache" 2>/dev/null || true)"
clock_mode="$(cat "$clock_mode_file" 2>/dev/null || printf 'compact')"
compact_text="$(date '+%A %H:%M')"
full_text="$(date '+%A, %d %B %Y • %H:%M')"
calendar_text="$(cal)"

if [[ "$clock_mode" == "full" ]]; then
    time_text="$full_text"
else
    time_text="$compact_text"
fi

if [[ -n "$weather_text" ]]; then
    text="$time_text • $weather_text"
    tooltip="$calendar_text"
else
    text="$time_text"
    tooltip="$calendar_text"
fi

jq -cn --arg text "$text" --arg tooltip "$tooltip" '{text: $text, tooltip: $tooltip, class: "idle"}'
