#!/bin/sh

set -eu

APP_REGEX='discord|vesktop'
VESKTOP_PROCESS_REGEX='(^|[[:space:]=/])vesktop([[:space:]]|$)|/\.config/vesktop([[:space:]]|$)'
DELIM="$(printf '\037')"

matches_app() {
    app_id="$1"
    binary="$2"
    name="$3"
    pid="$4"

    if printf '%s\n%s\n%s\n' "$app_id" "$binary" "$name" | grep -Eiq "$APP_REGEX"; then
        return 0
    fi

    if [ -z "$pid" ]; then
        return 1
    fi

    args="$(ps -p "$pid" -o args= 2>/dev/null || true)"
    [ -n "$args" ] && printf '%s\n' "$args" | grep -Eiq "$VESKTOP_PROCESS_REGEX"
}

stream_lines() {
    stream_type="$1"

    pactl --format=json list "$stream_type" | jq -r --arg stream_type "$stream_type" '
        .[]
        | [
            (if $stream_type == "sink-inputs" then "sink" else "source" end),
            (.index | tostring),
            (.mute | tostring),
            (.properties["pipewire.access.portal.app_id"] // ""),
            (.properties["application.process.binary"] // ""),
            (.properties["application.name"] // ""),
            (.properties["application.process.id"] // "")
          ]
        | join("\u001f")
    ' | while IFS="$DELIM" read -r kind id mute app_id binary name pid; do
        if matches_app "$app_id" "$binary" "$name" "$pid"; then
            printf '%s %s %s\n' "$kind" "$id" "$mute"
        fi
    done
}

MATCHES="$(printf '%s\n%s\n' "$(stream_lines sink-inputs)" "$(stream_lines source-outputs)" | grep -E '^(sink|source) ' || true)"

if [ -z "$MATCHES" ]; then
    notify-send "Discord Audio" "Keine aktiven Discord-Audio- oder Mikro-Streams gefunden"
    exit 0
fi

if printf '%s\n' "$MATCHES" | grep -q ' false$'; then
    TARGET_MUTE=1
    TITLE="Discord stumm"
    BODY="Discord-Sound und Discord-Mikrofon wurden stummgeschaltet"
else
    TARGET_MUTE=0
    TITLE="Discord aktiv"
    BODY="Discord-Sound und Discord-Mikrofon wurden wieder aktiviert"
fi

printf '%s\n' "$MATCHES" | while IFS=' ' read -r kind id _; do
    case "$kind" in
        sink)
            pactl set-sink-input-mute "$id" "$TARGET_MUTE"
            ;;
        source)
            pactl set-source-output-mute "$id" "$TARGET_MUTE"
            ;;
    esac
done

notify-send "$TITLE" "$BODY"
pkill -RTMIN+12 waybar 2>/dev/null || true
