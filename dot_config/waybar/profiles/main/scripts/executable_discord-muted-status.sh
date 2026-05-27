#!/bin/sh

set -eu

APP_REGEX='discord|vesktop'

stream_mutes() {
  stream_type="$1"

  pactl --format=json list "$stream_type" | jq -r --arg re "$APP_REGEX" '
    .[]
    | select(
        ((.properties["pipewire.access.portal.app_id"] // "") | test($re; "i"))
        or ((.properties["application.process.binary"] // "") | test($re; "i"))
        or ((.properties["application.name"] // "") | test($re; "i"))
      )
    | .mute
  '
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
