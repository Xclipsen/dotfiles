#!/usr/bin/env bash
set -euo pipefail

# NixOS liegt bei dir auf nvme0n1p6. UEFI bootet aber nicht direkt diese
# Btrfs-Partition, sondern den Bootloader auf der dazugehoerigen EFI-Partition.
target_root="/dev/nvme0n1p6"
target_esp="/dev/nvme0n1p8"

if [[ ! -b "$target_root" || ! -b "$target_esp" ]]; then
  echo "Erwartete $target_root und $target_esp, aber mindestens eines davon fehlt."
  lsblk -f
  exit 1
fi

esp_partuuid="$(lsblk -no PARTUUID "$target_esp" | tr -d '[:space:]')"

if [[ -z "${esp_partuuid:-}" ]]; then
  echo "Konnte PARTUUID von $target_esp nicht lesen."
  lsblk -o NAME,PATH,FSTYPE,PARTUUID,MOUNTPOINTS
  exit 1
fi

nix_hex="$(
  efibootmgr -v | awk -v uuid="$esp_partuuid" '
    BEGIN { IGNORECASE = 1 }
    /^Boot[[:xdigit:]]{4}\*/ && index($0, uuid) && /\\EFI\\SYSTEMD\\SYSTEMD-BOOTX64\.EFI/ {
      sub(/^Boot/, "", $1)
      sub(/\*.*/, "", $1)
      print $1
      exit
    }
    /^Boot[[:xdigit:]]{4}\*/ && index($0, uuid) {
      sub(/^Boot/, "", $1)
      sub(/\*.*/, "", $1)
      print $1
      exit
    }
  '
)"

if [[ -z "${nix_hex:-}" ]]; then
  echo "Konnte keinen UEFI-Booteintrag fuer $target_esp ($esp_partuuid) finden."
  efibootmgr -v
  exit 1
fi

echo "Setze BootNext auf NixOS bei $target_root ueber $target_esp (Boot${nix_hex}) und reboote..."
sudo efibootmgr -n "$nix_hex"
sudo reboot
