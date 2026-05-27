#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

chezmoi add --recursive \
  "$HOME/.bashrc" \
  "$HOME/.config/git/config" \
  "$HOME/.config/tmux/tmux.conf" \
  "$HOME/.config/yazi/yazi.toml" \
  "$HOME/.config/helix/config.toml" \
  "$HOME/.config/helix/languages.toml" \
  "$HOME/.config/uwsm/default" \
  "$HOME/.config/vlc" \
  "$HOME/.config/hypr/hyprland.conf" \
  "$HOME/.config/hypr/bindings.conf" \
  "$HOME/.config/hypr/monitors.conf" \
  "$HOME/.config/hypr/autostart.conf" \
  "$HOME/.config/hypr/input.conf" \
  "$HOME/.config/hypr/looknfeel.conf" \
  "$HOME/.config/hypr/envs.conf" \
  "$HOME/.config/hypr/hypridle.conf" \
  "$HOME/.config/hypr/hyprlock.conf" \
  "$HOME/.config/hypr/hyprsunset.conf" \
  "$HOME/.config/hypr/xdph.conf" \
  "$HOME/.config/hypr/bitwarden-zen-float.sh" \
  "$HOME/.config/waybar/config.jsonc" \
  "$HOME/.config/waybar/style.css" \
  "$HOME/.config/waybar/scripts" \
  "$HOME/.config/waybar/profiles/main/config.jsonc" \
  "$HOME/.config/waybar/profiles/main/style.css" \
  "$HOME/.config/waybar/profiles/main/scripts" \
  "$HOME/.config/omarchy/current/theme" \
  "$HOME/.config/omarchy/current/theme.name" \
  "$HOME/.config/omarchy/bash/tdl.sh" \
  "$HOME/.config/omarchy/branding/about.txt" \
  "$HOME/.config/omarchy/branding/screensaver.txt" \
  "$HOME/bin/audio-toggle.sh" \
  "$HOME/bin/discord-mute-toggle.sh"

mkdir -p "$repo_root/dot_config/omarchy/themes"
rsync -a --delete --exclude='.git/' "$HOME/.config/omarchy/themes/" "$repo_root/dot_config/omarchy/themes/"

rm -f "$repo_root/dot_config/omarchy/themes/aether"
printf '../../aether/theme\n' > "$repo_root/dot_config/omarchy/themes/symlink_aether"

pacman -Qqen | sort > "$repo_root/packages/pacman-explicit.txt"
pacman -Qqem | sort > "$repo_root/packages/aur-explicit.txt"
flatpak list --app --columns=application | sort > "$repo_root/packages/flatpak-apps.txt"
