#!/usr/bin/env bash

set -euo pipefail

ssh_host="ionos"
remote_dir="/var/www/html"
public_base_url="http://discord.xclipsen.de"
log_dir="${XDG_CACHE_HOME:-$HOME/.cache}/yazi-upload-discord"
status_file="$log_dir/status.json"
pid_file="$log_dir/upload.pid"
waybar_signal=13

ssh_opts=(
    -o ConnectTimeout=10
    -o ConnectionAttempts=1
    -o ServerAliveInterval=15
    -o ServerAliveCountMax=6
    -o TCPKeepAlive=yes
    -o IPQoS=throughput
)

rsync_ssh_cmd='ssh -o ConnectTimeout=10 -o ConnectionAttempts=1 -o ServerAliveInterval=15 -o ServerAliveCountMax=6 -o TCPKeepAlive=yes -o IPQoS=throughput'

url_encode() {
    printf '%s' "$1" | jq -sRr @uri
}

pango_escape() {
    printf '%s' "$1" | jq -sRr @html
}

notify() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send "$@"
    fi
}

refresh_waybar_upload_status() {
    pkill -RTMIN+"$waybar_signal" waybar 2>/dev/null || true
}

cleanup_upload_pid() {
    if [[ -f "$pid_file" ]] && [[ "$(<"$pid_file")" == "$$" ]]; then
        rm -f "$pid_file"
    fi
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

upload_label() {
    if [[ "$#" -eq 1 ]]; then
        basename -- "$1"
    else
        printf '%s files' "$#"
    fi
}

progress_bar() {
    local percent="$1"
    local width=20
    local filled=$(( percent * width / 100 ))
    local empty=$(( width - filled ))
    local filled_bar=""
    local empty_bar=""

    if (( filled > 0 )); then
        filled_bar="$(printf '%*s' "$filled" '' | tr ' ' '-')"
    fi
    if (( empty > 0 )); then
        empty_bar="$(printf '%*s' "$empty" '' | tr ' ' '-')"
    fi

    printf "<span foreground='#99ffdd'>%s</span><span foreground='#555555'>%s</span>" "$filled_bar" "$empty_bar"
}

run_rsync_with_progress() {
    local last_percent="-1"
    local line percent phase_marker phase_pid

    phase_marker="$log_dir/progress-$$"
    rm -f "$phase_marker"

    (
        sleep 2
        if [[ ! -e "$phase_marker" ]]; then
            write_upload_status "uploading" "󰓢 Checking remote..." "$label is checking the remote file state" "uploading" 0
        fi
    ) &
    phase_pid="$!"

    set +e
    stdbuf -oL -eL rsync -ah --outbuf=L --info=progress2 --partial --partial-dir=.rsync-partial -e "$rsync_ssh_cmd" -- "$@" "$ssh_host:$remote_dir/" 2>&1 \
        | stdbuf -o0 tr '\r' '\n' \
        | while IFS= read -r line; do
            printf '%s\n' "$line" >>"$log_file"
            if [[ "$line" =~ ([0-9]{1,3})% ]]; then
                percent="${BASH_REMATCH[1]}"
                if [[ "$percent" != "$last_percent" ]]; then
                    touch "$phase_marker"
                    last_percent="$percent"
                    write_upload_status "uploading" "󰓢 Uploading: $(pango_escape "$label") $(progress_bar "$percent") ${percent}%" "$label is uploading" "uploading" 0
                fi
            fi
        done
    local rsync_status="${PIPESTATUS[0]}"
    set -e
    kill "$phase_pid" 2>/dev/null || true
    rm -f "$phase_marker"
    return "$rsync_status"
}

if [[ "$#" -eq 0 ]]; then
    notify "Discord upload" "No file selected."
    exit 1
fi

label="$(upload_label "$@")"

for path in "$@"; do
    if [[ ! -f "$path" ]]; then
        notify "Discord upload failed" "Only regular files are supported: $(basename -- "$path")"
        write_upload_status "failed" "󰅚 Upload failed" "Only regular files are supported: $(basename -- "$path")" "failed" "$(( $(date +%s) + 5 ))"
        exit 1
    fi
done

mkdir -p "$log_dir"
printf '%s\n' "$$" >"$pid_file"
trap cleanup_upload_pid EXIT
trap 'write_upload_status "cancelled" "■ Upload cancelled" "$label upload cancelled" "failed" "$(( $(date +%s) + 5 ))"; exit 130' INT TERM

log_file="$log_dir/upload-$(date +%Y%m%d-%H%M%S).log"

if ! ssh "${ssh_opts[@]}" "$ssh_host" "test -w '$remote_dir'"; then
    write_upload_status "failed" "󰅚 Upload failed" "$ssh_host:$remote_dir is not writable by $(whoami). Fix ownership on the server." "failed" "$(( $(date +%s) + 8 ))"
    notify "Discord upload failed" "$ssh_host:$remote_dir is not writable. Fix ownership on the server."
    exit 1
fi

write_upload_status "uploading" "󰓢 Preparing upload: $(pango_escape "$label")" "$label is uploading" "uploading" 0

attempt=1
max_attempts=10
while true; do
    write_upload_status "uploading" "󰓢 Connecting..." "$label is uploading" "uploading" 0
    if run_rsync_with_progress "$@"; then
        break
    else
        status=$?
    fi

    if (( attempt >= max_attempts )); then
        write_upload_status "failed" "󰅚 Upload failed" "$label: upload failed after $attempt attempts. Log: $log_file" "failed" "$(( $(date +%s) + 8 ))"
        notify "Discord upload failed" "Upload failed after $attempt attempts. Log: $log_file"
        exit "$status"
    fi

    write_upload_status "uploading" "󰓢 Retrying upload: $attempt/$max_attempts" "$label: connection dropped, upload will continue" "uploading" 0
    printf 'Connection dropped. Upload will continue in 5 seconds (%d/%d).\n' "$attempt" "$max_attempts" >>"$log_file"
    sleep 5
    attempt=$((attempt + 1))
done

links=()
for path in "$@"; do
    name="$(basename -- "$path")"
    links+=("$public_base_url/$(url_encode "$name")")
done

if ! printf '%s\n' "${links[@]}" | wl-copy; then
    write_upload_status "failed" "󰅚 Link copy failed" "$label uploaded, but wl-copy failed. Log: $log_file" "failed" "$(( $(date +%s) + 8 ))"
    notify "Discord upload complete" "Upload complete, but the link could not be copied. Log: $log_file"
    exit 1
fi

if [[ "$#" -eq 1 ]]; then
    write_upload_status "done" "󰄬 Upload complete" "${links[0]}" "done" "$(( $(date +%s) + 5 ))"
    notify "Discord upload complete" "Link copied: ${links[0]}"
else
    write_upload_status "done" "󰄬 Uploads complete" "$# links copied to the clipboard." "done" "$(( $(date +%s) + 5 ))"
    notify "Discord upload complete" "$# links copied to the clipboard."
fi
