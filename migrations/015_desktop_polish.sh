#!/bin/bash
set -Eeuo pipefail
trap 'echo "Migration 015: linha $LINENO: $BASH_COMMAND" >&2' ERR
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
desktop=$(xdg-user-dir DESKTOP)
test -d "$desktop"
test "$desktop" != "$HOME"
test -f "$desktop/Navegador.desktop"
test -f "$desktop/WhatsApp.desktop"
test -n "${DISPLAY:-}"
command -v rsvg-convert >/dev/null
command -v pcmanfm >/dev/null
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/desktop-polish.XXXXXX")
for p in "$desktop/Navegador.desktop" "$desktop/WhatsApp.desktop" "$ice/menu" "$HOME/.config/pcmanfm"; do
 [[ ! -e "$p" ]] || cp -a --parents "$p" "$backup"
done
dir="$HOME/.local/share/bratatouille-015"
mkdir -p "$dir"
rsvg-convert -w 96 -h 96 assets/polish/whatsapp.svg > "$dir/whatsapp.png"
python3 - "$desktop" "$ice" "$dir" <<'PY'
import sys,re,xml.etree.ElementTree as ET
from pathlib import Path
desktop,ice,assets=map(Path,sys.argv[1:])
# A URL shortcut follows the already validated HTTPS handler, not executable trust.
(desktop/"Navegador.desktop").write_text("[Desktop Entry]\nType=Link\nName=Navegador\nURL=https://www.google.com/\nIcon=firefox-esr\n")
p=desktop/"WhatsApp.desktop"
p.write_text(re.sub(r"(?m)^Icon=.*$",lambda _:f"Icon={assets/'whatsapp.png'}",p.read_text()))
p=ice/"menu"
p.write_text(re.sub(r'(?m)^menu "Configurações" [^\n]+\{','menu "Ferramentas" "'+str(Path.home()/".local/share/bratatouille-v5/folder.svg")+'" {',p.read_text()))
ns="http://www.w3.org/2000/svg"
ET.register_namespace("",ns)
wall=ET.Element(f"{{{ns}}}svg",{"width":"1366","height":"768","viewBox":"0 0 1366 768"})
ET.SubElement(wall,f"{{{ns}}}rect",{"width":"1366","height":"768","fill":"#202820"})
logo=ET.parse("assets/bratatouille-symbol.svg").getroot()
logo.attrib.update({"x":"643","y":"330","width":"80","height":"108","opacity":"0.65"})
wall.append(logo)
ET.ElementTree(wall).write(assets/"wall.svg",encoding="utf-8")
PY
rsvg-convert "$dir/wall.svg" > "$dir/wall.png"
pcmanfm --set-wallpaper="$dir/wall.png" --wallpaper-mode=stretch
echo "Desktop atualizado. Backup: $backup"
