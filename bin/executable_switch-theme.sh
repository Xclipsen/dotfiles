#!/bin/sh

WAYBAR_DIR="$HOME/.config/waybar"
PROFILE_DIR="$WAYBAR_DIR/profiles"

PROFILE="$(find "$PROFILE_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort | walker -d -p "Waybar Profil")"

[ -z "$PROFILE" ] && exit 0

SRC="$PROFILE_DIR/$PROFILE"
CONFIG_SRC="$SRC/config.jsonc"
STYLE_SRC="$SRC/style.css"

[ ! -f "$CONFIG_SRC" ] && notify-send "Waybar" "config.jsonc fehlt in $PROFILE" && exit 1
[ ! -f "$STYLE_SRC" ] && notify-send "Waybar" "style.css fehlt in $PROFILE" && exit 1

ln -sfn "$CONFIG_SRC" "$WAYBAR_DIR/config.jsonc"
ln -sfn "$STYLE_SRC" "$WAYBAR_DIR/style.css"

if [ -d "$SRC/scripts" ]; then
    ln -sfn "$SRC/scripts" "$WAYBAR_DIR/scripts"
fi

pkill waybar
nohup waybar >/dev/null 2>&1 &
