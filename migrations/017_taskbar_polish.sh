#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
source="$ice/themes/BratatouilleFlat"
theme="$ice/themes/BratatouilleOlive"
test -s "$source/default.theme"
command -v rsvg-convert >/dev/null
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/taskbar-olive.XXXXXX")
for p in "$ice/theme" "$ice/prefoverride" "$theme"; do
 [[ ! -e "$p" ]] || cp -a --parents "$p" "$backup"
done
mkdir -p "$theme"
cp -a "$source/." "$theme/"
python3 - "$ice" "$theme" <<'PY'
from pathlib import Path
import re,sys
ice,theme=map(Path,sys.argv[1:])
def update(p,values):
    lines=p.read_text().splitlines() if p.exists() else []
    lines=[line for line in lines if not any(re.match(r"^\s*"+re.escape(k)+r"\s*=",line) for k in values)]
    p.write_text("\n".join(lines+[f"{k}={v}" for k,v in values.items()])+"\n")
s="rgb:30/3B/2E"
f="rgb:EA/E5/D9"
a="rgb:89/95/74"
b="rgb:20/28/20"
colors={"ColorDefaultTaskBar":s,"ColorToolButton":s,"ColorToolButtonText":f,"ColorNormalButton":s,"ColorNormalButtonText":f,"ColorActiveButton":a,"ColorActiveButtonText":b,"ColorNormalTaskBarApp":s,"ColorNormalTaskBarAppText":f,"ColorActiveTaskBarApp":a,"ColorActiveTaskBarAppText":b,"ColorMinimizedTaskBarApp":b,"ColorMinimizedTaskBarAppText":f,"ColorClock":"","ColorClockText":f,"ColorApm":s,"ColorApmText":f}
update(ice/"prefoverride",{**{k:f'"{v}"' for k,v in colors.items()},"ClockFontNameXft":'"DejaVu Sans:size=10"',"ApmFontNameXft":'"DejaVu Sans:size=10"'})
# Preserve the existing window look and use explicit native toolbar colors.
for name,color in {"taskbarbg":s,"taskbuttonbg":s,"taskbuttonactive":a,"taskbuttonminimized":b,"toolbuttonbg":s}.items():
    rows=['"4 42 1 1"','". c '+color+'"']+['"...."']*42
    (theme/"taskbar"/(name+".xpm")).write_text("/* XPM */\nstatic char *image[] = {\n"+",\n".join(rows)+"\n};\n")
PY
rsvg-convert -w 24 -h 30 -a assets/bratatouille-symbol.svg > "$theme/taskbar/start.png"
test -s "$theme/taskbar/start.png"
printf 'Theme="BratatouilleOlive/default.theme"\n' > "$ice/theme"
echo "Barra atualizada. Backup: $backup"
