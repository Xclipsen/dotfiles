#!/bin/sh

set -eu

direction=${1:-}
step=${2:-5}

case "$direction" in
  left)
    axis=horizontal
    opposite=right
    ;;
  right)
    axis=horizontal
    opposite=left
    ;;
  up)
    direction=top
    axis=vertical
    opposite=bottom
    ;;
  down)
    direction=bottom
    axis=vertical
    opposite=top
    ;;
  *)
    exit 0
    ;;
esac

sign=$(
  kitten @ ls | jq -r --arg dir "$direction" --arg opposite "$opposite" --arg wid "${KITTY_WINDOW_ID:-}" '
    def windows: .[]?.tabs[]?.windows[]?;
    def current_window:
      (
        if ($wid | length) > 0 then
          first(windows | select((.id | tostring) == $wid))
        else
          empty
        end
      ) // first(windows | select(.is_focused == true)) // first(windows | select(.is_active == true));

    current_window as $window |
    if (($window.neighbors[$dir] | length) > 0) then
      1
    elif (($window.neighbors[$opposite] | length) > 0) then
      -1
    else
      0
    end
  '
)

case "$sign" in
  1) increment=$step ;;
  -1) increment=$((-step)) ;;
  *) exit 0 ;;
esac

kitten @ resize-window --self --axis "$axis" --increment "$increment" >/dev/null
