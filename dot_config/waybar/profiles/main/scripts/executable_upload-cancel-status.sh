#!/usr/bin/env bash

set -euo pipefail

log_dir="${XDG_CACHE_HOME:-$HOME/.cache}/yazi-upload-discord"
status_file="$log_dir/status.json"
pid_file="$log_dir/upload.pid"

upload_running() {
    [[ -s "$pid_file" ]] || return 1

    local pid args
    pid="$(<"$pid_file")"
    [[ "$pid" =~ ^[0-9]+$ ]] || return 1
    kill -0 "$pid" 2>/dev/null || return 1

    args="$(ps -p "$pid" -o args= 2>/dev/null || true)"
    [[ "$args" == *"yazi-upload-discord.sh"* ]]
}

if [[ -s "$status_file" ]] && [[ "$(jq -r '.state // empty' "$status_file" 2>/dev/null || true)" == "uploading" ]] && upload_running; then
    jq -cn '{text: "■", tooltip: "Upload abbrechen", class: "uploading"}'
else
    jq -cn '{text: "", tooltip: "", class: "hidden"}'
fi
