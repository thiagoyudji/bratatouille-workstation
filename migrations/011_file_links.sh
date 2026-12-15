#!/bin/bash
set -Eeuo pipefail
command -v xdg-mime >/dev/null
test -f /usr/share/applications/pcmanfm.desktop
root="$HOME/.local/state/bratatouille-workstation/backups/file-links"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/mime.XXXXXX")
for p in "${XDG_CONFIG_HOME:-$HOME/.config}/mimeapps.list" "$HOME/.local/share/applications/mimeapps.list"; do
 if [[ -f "$p" ]]; then cp -a --parents "$p" "$backup"; fi
done
xdg-mime default pcmanfm.desktop inode/directory
xdg-mime default pcmanfm.desktop x-scheme-handler/file
test "$(xdg-mime query default inode/directory)" = pcmanfm.desktop
test "$(xdg-mime query default x-scheme-handler/file)" = pcmanfm.desktop
echo "Associacoes locais configuradas. Backup: $backup"
