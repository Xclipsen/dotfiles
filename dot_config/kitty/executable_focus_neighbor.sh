#!/bin/sh

set -eu

direction=${1:-}

case "$direction" in
  left|right|top|bottom) ;;
  up) direction=top ;;
  down) direction=bottom ;;
  *) exit 0 ;;
esac

state=$(kitten @ ls)

target_id=$(
  printf '%s\n' "$state" | jq -r --arg dir "$direction" --arg wid "${KITTY_WINDOW_ID:-}" '
    def windows: .[]?.tabs[]?.windows[]?;
    def current_window:
      (
        if ($wid | length) > 0 then
          first(windows | select((.id | tostring) == $wid))
        else
          empty
        end
      ) // first(windows | select(.is_focused == true)) // first(windows | select(.is_active == true));

    (current_window | .neighbors[$dir][0]?) // empty
  '
)

[ -n "$target_id" ] || exit 0

kitten @ focus-window --match "id:$target_id" >/dev/null
