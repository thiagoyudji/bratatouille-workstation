#!/bin/bash
set -Eeuo pipefail
test -n "${DISPLAY:-}"
command -v pcmanfm >/dev/null
command -v rsvg-convert >/dev/null
profile="${XDG_CONFIG_HOME:-$HOME/.config}/pcmanfm/default"
test -d "$profile"
root="$HOME/.local/state/bratatouille-workstation/backups/desktop"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/wallpaper-persist.XXXXXX")
cp -a "$profile" "$backup/profile"
trap 'echo "Falha na 019. Backup: $backup" >&2' ERR
dir="$HOME/.local/share/bratatouille-019"
mkdir -p "$dir"
python3 - "$dir" <<'PY'
from pathlib import Path
import sys,xml.etree.ElementTree as ET
p=Path(sys.argv[1])
ns="http://www.w3.org/2000/svg"
ET.register_namespace("",ns)
wall=ET.Element(f"{{{ns}}}svg",{"width":"1366","height":"768","viewBox":"0 0 1366 768"})
ET.SubElement(wall,f"{{{ns}}}rect",{"width":"1366","height":"768","fill":"#202820"})
logo=ET.parse("assets/bratatouille-symbol.svg").getroot()
logo.attrib.update({"x":"643","y":"330","width":"80","height":"108","opacity":"0.65"})
wall.append(logo)
ET.ElementTree(wall).write(p/"wall.svg",encoding="utf-8")
PY
wall="$dir/wall.png"
rsvg-convert "$dir/wall.svg" > "$wall.tmp"
mv "$wall.tmp" "$wall"
test -s "$wall"
pcmanfm --profile=default --set-wallpaper="$wall" --wallpaper-mode=stretch
python3 - "$profile" "$wall" <<'PY'
from pathlib import Path
import sys,time
profile,wall=map(Path,sys.argv[1:])
for _ in range(20):
    files=list(profile.glob("desktop-items-*.conf"))
    if files and all(f"wallpaper={wall}" in p.read_text().splitlines() for p in files):
        print("Wallpaper confirmado no perfil default.")
        break
    time.sleep(.5)
else:
    raise SystemExit("PCManFM nao confirmou persistencia. Execute no terminal normal da sessao grafica.")
PY
echo "Backup: $backup"
