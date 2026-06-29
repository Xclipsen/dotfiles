#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
packages_dir="$repo_root/packages"

mapfile_lines() {
  local file="$1"

  if [[ ! -f "$file" ]]; then
    return 0
  fi

  mapfile -t PACKAGE_LINES < <(grep -v '^[[:space:]]*$' "$file")
}

install_pacman_packages() {
  local file="$packages_dir/pacman-explicit.txt"

  command -v pacman >/dev/null 2>&1 || return 0

  mapfile_lines "$file"
  if (( ${#PACKAGE_LINES[@]} == 0 )); then
    return 0
  fi

  sudo pacman -S --needed --noconfirm "${PACKAGE_LINES[@]}"
}

install_aur_packages() {
  local file="$packages_dir/aur-explicit.txt"

  command -v yay >/dev/null 2>&1 || return 0

  mapfile_lines "$file"
  if (( ${#PACKAGE_LINES[@]} == 0 )); then
    return 0
  fi

  yay -S --needed --noconfirm "${PACKAGE_LINES[@]}"
}

install_flatpaks() {
  local file="$packages_dir/flatpak-apps.txt"

  command -v flatpak >/dev/null 2>&1 || return 0

  mapfile_lines "$file"
  if (( ${#PACKAGE_LINES[@]} == 0 )); then
    return 0
  fi

  flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  flatpak install -y flathub "${PACKAGE_LINES[@]}"
}

reload_user_units() {
  command -v systemctl >/dev/null 2>&1 || return 0
  systemctl --user daemon-reload >/dev/null 2>&1 || true
}

restart_desktop_bits() {
  if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    hyprctl reload >/dev/null 2>&1 || true
  fi

  if command -v omarchy >/dev/null 2>&1; then
    omarchy restart waybar >/dev/null 2>&1 || true
  fi
}

PACKAGE_LINES=()

install_pacman_packages
install_aur_packages
install_flatpaks
reload_user_units
restart_desktop_bits
