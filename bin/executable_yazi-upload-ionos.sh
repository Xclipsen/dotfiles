#!/bin/bash

set -euo pipefail

ssh_host="ionos"
remote_dir="/home/xclipsen/send"

ssh_opts=(
    -o ServerAliveInterval=15
    -o ServerAliveCountMax=6
    -o TCPKeepAlive=yes
    -o IPQoS=throughput
)

rsync_ssh_cmd='ssh -o ServerAliveInterval=15 -o ServerAliveCountMax=6 -o TCPKeepAlive=yes -o IPQoS=throughput'

if [[ "$#" -eq 0 ]]; then
    printf 'Keine Datei oder kein Ordner ausgewaehlt.\n'
    printf 'Weiter mit Enter...'
    read -r _ || true
    exit 1
fi

printf 'Folgende Auswahl nach %s:%s/ hochladen?\n' "$ssh_host" "$remote_dir"
for path in "$@"; do
    printf ' - %s\n' "$path"
done

printf '\nFortfahren? [y/N] '
if ! read -r answer; then
    answer=""
fi

case "$answer" in
    y|Y|yes|YES|Yes)
        ssh "${ssh_opts[@]}" "$ssh_host" "mkdir -p '$remote_dir'"

        attempt=1
        max_attempts=10
        while true; do
            if rsync -ah --info=progress2 --partial --append-verify -e "$rsync_ssh_cmd" -- "$@" "$ssh_host:$remote_dir/"; then
                break
            else
                status=$?
            fi
            if (( attempt >= max_attempts )); then
                printf '\nUpload nach %d Versuchen fehlgeschlagen.\n' "$attempt"
                exit "$status"
            fi

            printf '\nVerbindung abgebrochen. Upload wird in 5 Sekunden fortgesetzt (%d/%d).\n' "$attempt" "$max_attempts"
            sleep 5
            attempt=$((attempt + 1))
        done
        ;;
    *)
        printf 'Abgebrochen.\n'
        ;;
esac

printf 'Weiter mit Enter...'
read -r _ || true
