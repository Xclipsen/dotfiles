#!/usr/bin/env bash

set -u

target_class="zen"
target_title_re='^Extension: .*Bitwarden.*$'
initial_title_re='^Zen Browser$'
target_width=460
target_height=780

normalize_addr() {
  if [[ "$1" == 0x* ]]; then
    printf '%s\n' "$1"
  else
    printf '0x%s\n' "$1"
  fi
}

get_client_json() {
  local addr="$1"

  hyprctl clients -j | jq -c --arg addr "$addr" '.[] | select(.address == $addr)' | head -n1
}

position_window() {
  local addr="$1"
  local ensure_floating="${2:-false}"
  local client_json floating monitor_id monitor_json
  local mon_x mon_y mon_w mon_h pos_x pos_y

  client_json="$(get_client_json "$addr")"
  [[ -n "$client_json" ]] || return 0

  floating="$(jq -r '.floating' <<< "$client_json")"
  monitor_id="$(jq -r '.monitor' <<< "$client_json")"

  monitor_json="$(hyprctl monitors -j | jq -c --argjson id "$monitor_id" '.[] | select(.id == $id)' | head -n1)"
  [[ -n "$monitor_json" ]] || return 0

  mon_x="$(jq -r '.x' <<< "$monitor_json")"
  mon_y="$(jq -r '.y' <<< "$monitor_json")"
  mon_w="$(jq -r '.width' <<< "$monitor_json")"
  mon_h="$(jq -r '.height' <<< "$monitor_json")"
  pos_x=$(( mon_x + (mon_w - target_width) / 2 ))
  pos_y=$(( mon_y + (mon_h - target_height) / 2 ))

  if [[ "$ensure_floating" == "true" && "$floating" != "true" ]]; then
    hyprctl dispatch setfloating address:"$addr" >/dev/null 2>&1 || true
  fi

  if [[ "$floating" == "true" || "$ensure_floating" == "true" ]]; then
    hyprctl dispatch resizewindowpixel exact "$target_width" "$target_height",address:"$addr" >/dev/null 2>&1 || true
    hyprctl dispatch movewindowpixel exact "$pos_x" "$pos_y",address:"$addr" >/dev/null 2>&1 || true
  fi
}

apply_to_window() {
  local addr="$1"
  local client_json class title

  client_json="$(get_client_json "$addr")"
  [[ -n "$client_json" ]] || return 0

  class="$(jq -r '.class' <<< "$client_json")"
  title="$(jq -r '.title' <<< "$client_json")"

  [[ "$class" == "$target_class" ]] || return 0
  [[ "$title" =~ $target_title_re ]] || return 0

  position_window "$addr" true
}

prefloat_candidate() {
  local addr="$1"
  local client_json class title floating

  client_json="$(get_client_json "$addr")"
  [[ -n "$client_json" ]] || return 0

  class="$(jq -r '.class' <<< "$client_json")"
  title="$(jq -r '.title' <<< "$client_json")"
  floating="$(jq -r '.floating' <<< "$client_json")"

  [[ "$class" == "$target_class" ]] || return 0

  if [[ "$title" =~ $target_title_re ]]; then
    position_window "$addr" true
    return 0
  fi

  [[ "$title" =~ $initial_title_re ]] || return 0
  [[ "$floating" == "false" ]] || return 0

  position_window "$addr" true

  (
    sleep 0.8
    client_json="$(get_client_json "$addr")"
    [[ -n "$client_json" ]] || exit 0

    title="$(jq -r '.title' <<< "$client_json")"
    floating="$(jq -r '.floating' <<< "$client_json")"

    if [[ "$title" =~ $target_title_re ]]; then
      position_window "$addr" true
    elif [[ "$floating" == "true" ]]; then
      hyprctl dispatch settiled address:"$addr" >/dev/null 2>&1 || true
    fi
  ) &
}

scan_existing() {
  hyprctl clients -j | jq -r --arg class "$target_class" '.[] | select(.class == $class) | .address' | while read -r addr; do
    [[ -n "$addr" ]] || continue
    apply_to_window "$addr"
  done
}

handle_event() {
  local line="$1"
  local payload addr

  case "$line" in
    'openwindow>>'*)
      payload="${line#*>>}"
      addr="${payload%%,*}"
      [[ -n "$addr" ]] || return 0
      prefloat_candidate "$(normalize_addr "$addr")"
      ;;
    'windowtitlev2>>'*)
      payload="${line#*>>}"
      addr="${payload%%,*}"
      [[ -n "$addr" ]] || return 0
      apply_to_window "$(normalize_addr "$addr")"
      ;;
  esac
}

scan_existing

socket_path="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
socat -U - "UNIX-CONNECT:$socket_path" | while read -r line; do
  handle_event "$line"
done
