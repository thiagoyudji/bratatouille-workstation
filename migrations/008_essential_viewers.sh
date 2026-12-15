#!/bin/bash
set -Eeuo pipefail
trap 'echo "Migration 008: falha na linha $LINENO: $BASH_COMMAND" >&2' ERR
command -v xdg-mime >/dev/null
sudo apt-get update
sudo apt-get install -y --no-install-recommends ristretto evince
root="${XDG_CONFIG_HOME:-$HOME/.config}"
backup_root="$HOME/.local/state/bratatouille-workstation/backups/viewers"
mkdir -p -m 700 "$backup_root"
backup=$(mktemp -d "$backup_root/mime.XXXXXX")
for p in "$root/mimeapps.list" "$HOME/.local/share/applications/mimeapps.list"; do
 if [[ -f "$p" ]]; then cp -a --parents "$p" "$backup"; fi
done
for entry in org.xfce.ristretto.desktop org.gnome.Evince.desktop; do
 test -f "/usr/share/applications/$entry"
done
for mime in image/png image/jpeg image/gif image/webp image/bmp image/tiff; do
 xdg-mime default org.xfce.ristretto.desktop "$mime"
 test "$(xdg-mime query default "$mime")" = org.xfce.ristretto.desktop
done
xdg-mime default org.gnome.Evince.desktop application/pdf
test "$(xdg-mime query default application/pdf)" = org.gnome.Evince.desktop
echo "Visualizadores instalados. Backup: $backup"
