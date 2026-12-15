#!/bin/bash
set -Eeuo pipefail
command -v rsvg-convert >/dev/null
command -v icewm >/dev/null
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
theme="$ice/themes/BratatouillePolish"
icons="$HOME/.local/share/bratatouille-v5"
test -d "$icons"
test -f "$ice/themes/Bratatouille/default.theme"
backup=$(mktemp -d "$HOME/bratatouille-polish-backup.XXXXXX")
for p in "$ice/theme" "$ice/preferences" "$ice/toolbar" "$theme" "$icons/whatsapp.svg"; do
 if [[ -e "$p" ]]; then cp -a --parents "$p" "$backup"; else printf '%s\n' "$p" >> "$backup/absent"; fi
done
echo "Backup: $backup"
mkdir -p "$theme/taskbar"
cp -a "$ice/themes/Bratatouille/." "$theme/"
cp config/polish/default.theme "$theme/default.theme"
rsvg-convert -h 28 -a assets/bratatouille-symbol.svg > "$theme/taskbar/icewm.png"
install -m 644 assets/polish/whatsapp.svg "$icons/whatsapp.svg"
# Native motif decorations provide visible controls without custom pixmap dependencies.
printf 'Theme="BratatouillePolish/default.theme"\n' > "$ice/theme"
while IFS= read -r line; do
 key=${line%%=*}
 sed -i "/^[[:space:]]*$key[[:space:]]*=/d" "$ice/preferences"
 printf '%s\n' "$line" >> "$ice/preferences"
done < config/polish/preferences
printf 'prog "Arquivos" "%s/folder.svg" pcmanfm\nprog "Navegador" firefox-esr firefox-esr\n' "$icons" > "$ice/toolbar"
test -s "$theme/taskbar/icewm.png"
echo 'Visual atualizado; reabra a sessao.'
