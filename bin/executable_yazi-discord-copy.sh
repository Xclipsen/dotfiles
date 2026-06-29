#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  printf 'Select exactly one file for Discord paste.\n' >&2
  exit 1
fi

file_path="$1"

if [ ! -f "$file_path" ]; then
  printf 'Only regular files are supported.\n' >&2
  exit 1
fi

mime_type="$(file --mime-type -Lb -- "$file_path")"

case "$mime_type" in
  image/*)
    wl-copy -t "$mime_type" < "$file_path"
    ;;
  text/*)
    wl-copy -t "$mime_type" < "$file_path"
    ;;
  *)
    printf 'Discord paste works reliably only for images; got %s.\n' "$mime_type" >&2
    exit 1
    ;;
esac
