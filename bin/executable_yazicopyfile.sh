#!/usr/bin/env bash
set -euo pipefail

sel="${YAZI_SELECTED:-${YAZI_FILE:-}}"
[ -n "$sel" ] || exit 1

# URI-Liste bauen (eine URI pro Zeile)
# \r\n ist erlaubt/üblich für text/uri-list
out=""
while IFS= read -r f; do
  [ -n "$f" ] || continue
  abs="$(readlink -f -- "$f")"
  out+="file://$abs"$'\r\n'
done <<< "$sel"

printf "%s" "$out" | wl-copy -t text/uri-list
