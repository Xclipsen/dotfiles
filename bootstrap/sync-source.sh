#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

targets=(
  "$HOME/.bash_profile"
  "$HOME/.profile"
  "$HOME/.zshrc"
  "$HOME/.ignore"
  "$HOME/.XCompose"
  "$HOME/.bashrc"
  "$HOME/.config/git/config"
  "$HOME/.config/git/ignore"
  "$HOME/.config/alacritty/alacritty.toml"
  "$HOME/.config/autostart/activitywatch.desktop"
  "$HOME/.config/autostart/localsend_app.desktop"
  "$HOME/.config/autostart/org.fcitx.Fcitx5.desktop"
  "$HOME/.config/autostart/walker.desktop"
  "$HOME/.config/btop/btop.conf"
  "$HOME/.config/cliamp/config.toml"
  "$HOME/.config/codebook/codebook.toml"
  "$HOME/.config/elephant/calc.toml"
  "$HOME/.config/elephant/desktopapplications.toml"
  "$HOME/.config/elephant/symbols.toml"
  "$HOME/.config/environment.d"
  "$HOME/.config/fastfetch/config.jsonc"
  "$HOME/.config/fcitx5/conf/clipboard.conf"
  "$HOME/.config/fcitx5/conf/notifications.conf"
  "$HOME/.config/fcitx5/conf/xcb.conf"
  "$HOME/.config/fcitx5/profile"
  "$HOME/.config/fish/conf.d/uv.env.fish"
  "$HOME/.config/fontconfig/fonts.conf"
  "$HOME/.config/gh/config.yml"
  "$HOME/.config/ghostty/config"
  "$HOME/.config/gtk-3.0/bookmarks"
  "$HOME/.config/gtk-3.0/settings.ini"
  "$HOME/.config/gtk-4.0/settings.ini"
  "$HOME/.config/hyprland-preview-share-picker/config.yaml"
  "$HOME/.config/imv/config"
  "$HOME/.config/kitty"
  "$HOME/.config/lazydocker/config.yml"
  "$HOME/.config/lazygit/config.yml"
  "$HOME/.config/mako/config"
  "$HOME/.config/mimeapps.list"
  "$HOME/.config/mise/config.toml"
  "$HOME/.config/mpv/input.conf"
  "$HOME/.config/nvim"
  "$HOME/.config/nvim/lua/plugins/theme.lua"
  "$HOME/.config/opencode/.gitignore"
  "$HOME/.config/opencode/opencode.json"
  "$HOME/.config/opencode/package-lock.json"
  "$HOME/.config/opencode/package.json"
  "$HOME/.config/opencode/tui.json"
  "$HOME/.config/pavucontrol.ini"
  "$HOME/.config/pdfarranger/config.ini"
  "$HOME/.config/qalculate/qalc.cfg"
  "$HOME/.config/shpool/config.toml"
  "$HOME/.config/spotify-player/app.toml"
  "$HOME/.config/starship.toml"
  "$HOME/.config/swayosd/config.toml"
  "$HOME/.config/swayosd/style.css"
  "$HOME/.config/systemd/user/gsr-replay.service"
  "$HOME/.config/tmux"
  "$HOME/.config/tmux/tmux.conf"
  "$HOME/.config/user-dirs.dirs"
  "$HOME/.config/helix/config.toml"
  "$HOME/.config/helix/languages.toml"
  "$HOME/.config/uwsm/default"
  "$HOME/.config/uwsm/env"
  "$HOME/.config/vlc"
  "$HOME/.config/voxtype/config.toml"
  "$HOME/.config/walker/config.toml"
  "$HOME/.config/wiremix/wiremix.toml"
  "$HOME/.config/xdg-terminals.list"
  "$HOME/.config/yazi"
  "$HOME/.config/hypr/hyprland.conf"
  "$HOME/.config/hypr/bindings.conf"
  "$HOME/.config/hypr/monitors.conf"
  "$HOME/.config/hypr/autostart.conf"
  "$HOME/.config/hypr/input.conf"
  "$HOME/.config/hypr/looknfeel.conf"
  "$HOME/.config/hypr/envs.conf"
  "$HOME/.config/hypr/hypridle.conf"
  "$HOME/.config/hypr/hyprlock.conf"
  "$HOME/.config/hypr/hyprsunset.conf"
  "$HOME/.config/hypr/xdph.conf"
  "$HOME/.config/hypr/bitwarden-zen-float.sh"
  "$HOME/.config/waybar/config.jsonc"
  "$HOME/.config/waybar/style.css"
  "$HOME/.config/waybar/scripts"
  "$HOME/.config/waybar/profiles/mhdzli"
  "$HOME/.config/waybar/profiles/zilero"
  "$HOME/.config/waybar/profiles/main/config.jsonc"
  "$HOME/.config/waybar/profiles/main/style.css"
  "$HOME/.config/waybar/profiles/main/scripts"
  "$HOME/.config/omarchy/current/theme"
  "$HOME/.config/omarchy/current/theme.name"
  "$HOME/.config/omarchy/bash/tdl.sh"
  "$HOME/.config/omarchy/branding/about.txt"
  "$HOME/.config/omarchy/branding/screensaver.txt"
  "$HOME/bin/audio-toggle.sh"
  "$HOME/bin/discord-mute-toggle.sh"
  "$HOME/bin/eth-toggle"
  "$HOME/bin/fzcfile"
  "$HOME/bin/nixboot.sh"
  "$HOME/bin/switch-theme.sh"
  "$HOME/bin/winboot.sh"
  "$HOME/bin/yazi-discord-copy.sh"
  "$HOME/bin/yazi-file-clipboard.py"
  "$HOME/bin/yazi-upload-discord-cancel.sh"
  "$HOME/bin/yazi-upload-discord.sh"
  "$HOME/bin/yazi-upload-ionos.sh"
  "$HOME/bin/yazicopyfile.sh"
  "$HOME/bin/zen-focus-or-launch"
  "$HOME/.local/bin/gsr-replay-saved"
  "$HOME/.local/bin/gsr-replay-start"
  "$HOME/.local/bin/gsr-save-clip"
)

template_targets=(
  "$HOME/.bash_profile"
  "$HOME/.config/autostart/activitywatch.desktop"
  "$HOME/.config/gtk-3.0/bookmarks"
  "$HOME/.config/hypr/autostart.conf"
  "$HOME/.config/hypr/bindings.conf"
  "$HOME/.config/mako/config"
  "$HOME/.config/nvim/lua/plugins/theme.lua"
  "$HOME/.config/waybar/profiles/main/config.jsonc"
  "$HOME/.config/yazi"
)

template_source_paths=(
  "$repo_root"
)

is_template_target() {
  local candidate=$1
  local template_target

  for template_target in "${template_targets[@]}"; do
    [[ "$candidate" == "$template_target" ]] && return 0
  done

  return 1
}

existing_targets=()
existing_template_targets=()

for target in "${targets[@]}"; do
  if [[ -e "$target" ]]; then
    if is_template_target "$target"; then
      existing_template_targets+=("$target")
    else
      existing_targets+=("$target")
    fi
  elif [[ -n "$(chezmoi managed --path-style absolute "$target")" ]]; then
    chezmoi forget --force "$target"
  fi
done

if ((${#existing_targets[@]})); then
  chezmoi add --force --recursive "${existing_targets[@]}"
fi

if ((${#existing_template_targets[@]})); then
  chezmoi add --force --recursive --template "${existing_template_targets[@]}"
  find "${template_source_paths[@]}" -type f -name '*.tmpl' -exec perl -0pi -e 's/\Q$ENV{HOME}\E/{{ .chezmoi.homeDir }}/g' {} +
fi

find "$repo_root" -type f \( -name '*.bak' -o -name '*.bak.*' -o -name '*.log' \) -delete

mkdir -p "$repo_root/dot_config/omarchy/themes"
rsync -a --delete --exclude='.git/' "$HOME/.config/omarchy/themes/" "$repo_root/dot_config/omarchy/themes/"

rm -f "$repo_root/dot_config/omarchy/themes/aether"
printf '../../aether/theme\n' > "$repo_root/dot_config/omarchy/themes/symlink_aether"

pacman -Qqen | sort > "$repo_root/packages/pacman-explicit.txt"
pacman -Qqem | sort > "$repo_root/packages/aur-explicit.txt"
flatpak list --app --columns=application | sort > "$repo_root/packages/flatpak-apps.txt"
