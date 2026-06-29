#!/usr/bin/env bash

set -euo pipefail

log_dir="${XDG_CACHE_HOME:-$HOME/.cache}/yazi-upload-discord"
status_file="$log_dir/status.json"
pid_file="$log_dir/upload.pid"
waybar_signal=13

refresh_waybar_upload_status() {
    pkill -RTMIN+"$waybar_signal" waybar 2>/dev/null || true
}

write_upload_status() {
    local state="$1"
    local text="$2"
    local tooltip="$3"
    local class="$4"
    local expires="${5:-0}"

    mkdir -p "$log_dir"
    jq -cn \
        --arg state "$state" \
        --arg text "$text" \
        --arg tooltip "$tooltip" \
        --arg class "$class" \
        --argjson expires "$expires" \
        '{state: $state, text: $text, tooltip: $tooltip, class: $class, expires: $expires}' >"$status_file"
    refresh_waybar_upload_status
}

kill_tree() {
    local pid="$1"
    local child

    while IFS= read -r child; do
        [[ -n "$child" ]] && kill_tree "$child"
    done < <(pgrep -P "$pid" 2>/dev/null || true)

    kill -TERM "$pid" 2>/dev/null || true
}

if [[ ! -s "$pid_file" ]]; then
    write_upload_status "cancelled" "■ No upload running" "No active Discord upload found" "failed" "$(( $(date +%s) + 3 ))"
    exit 0
fi

pid="$(<"$pid_file")"
if [[ ! "$pid" =~ ^[0-9]+$ ]] || ! kill -0 "$pid" 2>/dev/null; then
    rm -f "$pid_file"
    write_upload_status "cancelled" "■ No upload running" "No active Discord upload found" "failed" "$(( $(date +%s) + 3 ))"
    exit 0
fi

args="$(ps -p "$pid" -o args= 2>/dev/null || true)"
if [[ "$args" != *"yazi-upload-discord.sh"* ]]; then
    write_upload_status "cancelled" "■ No upload running" "Stored PID does not belong to Discord upload" "failed" "$(( $(date +%s) + 3 ))"
    exit 1
fi

write_upload_status "cancelled" "■ Upload cancelled" "Discord upload stopped" "failed" "$(( $(date +%s) + 5 ))"
kill_tree "$pid"
sleep 1

if kill -0 "$pid" 2>/dev/null; then
    while IFS= read -r child; do
        [[ -n "$child" ]] && kill -KILL "$child" 2>/dev/null || true
    done < <(pgrep -P "$pid" 2>/dev/null || true)
    kill -KILL "$pid" 2>/dev/null || true
fi

rm -f "$pid_file"
