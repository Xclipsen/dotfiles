#!/bin/sh

set -eu

APP_REGEX='discord|vesktop'

stream_lines() {
    stream_type="$1"

    pactl --format=json list "$stream_type" | jq -r --arg re "$APP_REGEX" --arg stream_type "$stream_type" '
        .[]
        | select(
            ((.properties["pipewire.access.portal.app_id"] // "") | test($re; "i"))
            or ((.properties["application.process.binary"] // "") | test($re; "i"))
            or ((.properties["application.name"] // "") | test($re; "i"))
        )
        | if $stream_type == "sink-inputs" then
              "sink \(.index) \(.mute)"
          else
              "source \(.index) \(.mute)"
          end
    '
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
