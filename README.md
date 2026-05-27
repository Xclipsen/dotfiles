# Dotfiles Restore

Dieses Repo ist die Restore-Quelle fuer dein Omarchy-System.

## Restore auf frischem System

Ein-Befehl-Variante nach dem Push auf GitHub:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Xclipsen/dotfiles/main/bootstrap/restore.sh)"
```

Manuell in zwei Schritten:

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply Xclipsen
bash ~/.local/share/chezmoi/bootstrap/install-packages.sh
```

Was der Restore macht:

- zieht alle `chezmoi`-verwalteten Dotfiles
- stellt Omarchy-, Hyprland- und Waybar-Konfiguration wieder her
- installiert explizite `pacman`-, `AUR`- und `flatpak`-Pakete aus `packages/`

## Lokalen Stand wieder ins Repo syncen

Wenn du neue Config-Aenderungen oder neue Pakete aufgenommen hast:

```bash
bash ~/.local/share/chezmoi/bootstrap/sync-source.sh
```

Danach wie gewohnt pruefen und nach GitHub pushen.

## Absichtlich nicht vollautomatisch enthalten

- Browser-Profile und Logins
- SSH-/GPG-Keys
- `.env`-Dateien, Tokens, Secrets
- beliebige App-Daten ausser den hier eingecheckten Konfigurationen
