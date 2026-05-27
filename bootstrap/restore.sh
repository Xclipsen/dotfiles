#!/usr/bin/env bash

set -euo pipefail

if ! command -v chezmoi >/dev/null 2>&1; then
  sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
  export PATH="$HOME/.local/bin:$PATH"
fi

chezmoi init --apply Xclipsen
bash "$HOME/.local/share/chezmoi/bootstrap/install-packages.sh"
