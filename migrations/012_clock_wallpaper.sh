#!/bin/bash
set -Eeuo pipefail
command -v conky >/dev/null
command -v pcmanfm >/dev/null
command -v rsvg-convert >/dev/null
test -n "${DISPLAY:-}"
conf="$HOME/.config/bratatouille/clock.conf"
test -s "$conf"
root="$HOME/.local/state/bratatouille-workstation/backups/desktop"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/clock-v2.XXXXXX")
for p in "$conf" "$HOME/.config/pcmanfm" "$HOME/.config/bratatouille/forest-v2.png"; do
 [[ ! -e "$p" ]] || cp -a --parents "$p" "$backup"
done
python3 - "$conf" <<'PY'
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
conf=Path(sys.argv[1])
old=conf.read_text()
assert "own_window_type='normal'" in old or "own_window_type='utility'" in old
conf.write_text(old.replace("own_window_type='normal'", "own_window_type='utility'"))
ns="http://www.w3.org/2000/svg"
ET.register_namespace("",ns)
wall=ET.Element(f"{{{ns}}}svg",{"width":"1366","height":"768","viewBox":"0 0 1366 768"})
ET.SubElement(wall,f"{{{ns}}}rect",{"width":"1366","height":"768","fill":"#202820"})
logo=ET.parse("assets/bratatouille-symbol.svg").getroot()
logo.attrib.update({"x":"1210","y":"24","width":"120","height":"162","opacity":"0.85"})
wall.append(logo)
ET.ElementTree(wall).write(conf.parent/"forest-v2.svg",encoding="utf-8")
PY
wall="$HOME/.config/bratatouille/forest-v2.png"
rsvg-convert "$HOME/.config/bratatouille/forest-v2.svg" > "$wall.tmp"
mv "$wall.tmp" "$wall"
pcmanfm --set-wallpaper="$wall" --wallpaper-mode=stretch
test -s "$wall"
echo "Relogio e wallpaper atualizados; reabra a sessao. Backup: $backup"
