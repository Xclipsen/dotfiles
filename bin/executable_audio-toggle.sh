#!/bin/sh

SINK="@DEFAULT_AUDIO_SINK@"
SOURCE="@DEFAULT_AUDIO_SOURCE@"

SINK_STATE_FILE="/tmp/audio_toggle_sink_volume"
SOURCE_STATE_FILE="/tmp/audio_toggle_source_volume"

SINK_STATUS="$(wpctl get-volume "$SINK" 2>/dev/null)"
SOURCE_STATUS="$(wpctl get-volume "$SOURCE" 2>/dev/null)"

if echo "$SINK_STATUS" | grep -q '\[MUTED\]' && echo "$SOURCE_STATUS" | grep -q '\[MUTED\]'; then
    if [ -f "$SINK_STATE_FILE" ]; then
        OLD_SINK_VOL="$(cat "$SINK_STATE_FILE")"
    else
        OLD_SINK_VOL="0.5"
    fi

    if [ -f "$SOURCE_STATE_FILE" ]; then
        OLD_SOURCE_VOL="$(cat "$SOURCE_STATE_FILE")"
    else
        OLD_SOURCE_VOL="1.0"
    fi

    wpctl set-volume "$SINK" "$OLD_SINK_VOL"
    wpctl set-volume "$SOURCE" "$OLD_SOURCE_VOL"
    wpctl set-mute "$SINK" 0
    wpctl set-mute "$SOURCE" 0

    notify-send "Audio enabled" "Speakers and microphone are back on"
else
    CURRENT_SINK_VOL="$(echo "$SINK_STATUS" | awk '{print $2}')"
    CURRENT_SOURCE_VOL="$(echo "$SOURCE_STATUS" | awk '{print $2}')"

    echo "$CURRENT_SINK_VOL" > "$SINK_STATE_FILE"
    echo "$CURRENT_SOURCE_VOL" > "$SOURCE_STATE_FILE"

    wpctl set-volume "$SINK" 0
    wpctl set-volume "$SOURCE" 0
    wpctl set-mute "$SINK" 1
    wpctl set-mute "$SOURCE" 1

    notify-send "Audio muted" "Speakers and microphone have been muted"
fi

sleep 0.05
pkill -RTMIN+11 waybar
pkill -RTMIN+14 waybar
