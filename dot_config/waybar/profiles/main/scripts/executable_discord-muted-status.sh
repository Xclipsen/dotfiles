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

stream_mutes() {
  stream_type="$1"

  pactl --format=json list "$stream_type" | jq -r '
    .[]
    | [
        (.mute | tostring),
        (.properties["pipewire.access.portal.app_id"] // ""),
        (.properties["application.process.binary"] // ""),
        (.properties["application.name"] // ""),
        (.properties["application.process.id"] // "")
      ]
    | join("\u001f")
  ' | while IFS="$DELIM" read -r mute app_id binary name pid; do
    if matches_app "$app_id" "$binary" "$name" "$pid"; then
      printf '%s\n' "$mute"
    fi
  done
}

MATCHES="$(printf '%s\n%s\n' "$(stream_mutes sink-inputs)" "$(stream_mutes source-outputs)" | grep -E '^(true|false)$' || true)"

if [ -z "$MATCHES" ]; then
  printf '{"text":"","tooltip":"Discord: kein aktiver Stream","class":"hidden"}\n'
  exit 0
fi

if printf '%s\n' "$MATCHES" | grep -q '^false$'; then
  printf '{"text":"","tooltip":"Discord: aktiv","class":"hidden"}\n'
  exit 0
fi

printf '{"text":"󰙯","tooltip":"Discord: stumm","class":"muted"}\n'
