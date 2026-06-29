#!/usr/bin/env bash
set -euo pipefail

# Finde Boot#### von "Windows Boot Manager"
win_hex="$(efibootmgr | awk -F'[* ]+' '/Windows Boot Manager/ {gsub("Boot","",$1); print $1; exit}')"

if [[ -z "${win_hex:-}" ]]; then
  echo "Konnte 'Windows Boot Manager' in efibootmgr nicht finden."
  efibootmgr
  exit 1
fi

echo "Setze BootNext auf Windows (Boot${win_hex}) und reboote..."
sudo efibootmgr -n "$win_hex"
sudo reboot
