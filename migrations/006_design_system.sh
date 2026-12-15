#!/bin/bash
set -Eeuo pipefail
command -v icewm >/dev/null
command -v rsvg-convert >/dev/null
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
theme="$ice/themes/BratatouilleForest"
backup_root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$backup_root"
backup=$(mktemp -d "$backup_root/forest.XXXXXX")
for p in "$ice/theme" "$ice/preferences" "$theme"; do
 if [[ -e "$p" ]]; then cp -a --parents "$p" "$backup"; fi
done
mkdir -p "$theme/taskbar"
python3 - "$theme" <<'PY'
import json, sys
from pathlib import Path
p=Path(sys.argv[1])
t=json.loads(Path("design/forest-v1.json").read_text())
c=t["colors"]
def xpm(path,w,h,bg,fg,points=()):
    pts=set(points)
    rows=[''.join('X' if (x,y) in pts else '.' for x in range(w)) for y in range(h)]
    lines=[f'{w} {h} 2 1',f'. c {bg}',f'X c {fg}',*rows]
    path.write_text('/* XPM */\nstatic char *image[] = {\n'+',\n'.join('"'+s+'"' for s in lines)+'\n};\n')
s=c["surface"]; b=c["background"]; f=c["textPrimary"]; a=c["accent"]
opts={"Look":"pixmap","TitleBarHeight":34,"BorderSizeX":2,"BorderSizeY":2,"TitleButtonsLeft":"","TitleButtonsRight":"xmi","TitleButtonsSupported":"xmi","ColorActiveTitleBar":s,"ColorNormalTitleBar":b,"ColorActiveTitleBarText":f,"ColorNormalTitleBarText":f,"ColorActiveBorder":s,"ColorNormalBorder":b,"ColorDefaultTaskBar":s,"ColorNormalTaskBarApp":s,"ColorNormalTaskBarAppText":f,"ColorActiveTaskBarApp":a,"ColorActiveTaskBarAppText":b,"ColorMinimizedTaskBarApp":b,"ColorMinimizedTaskBarAppText":f,"ColorNormalMenu":b,"ColorNormalMenuItemText":f,"ColorActiveMenuItem":a,"ColorActiveMenuItemText":b,"ColorClock":s,"ColorClockText":f,"TitleFontNameXft":"DejaVu Sans:size=11:bold","MenuFontNameXft":"DejaVu Sans:size=11"}
(p/"default.theme").write_text('ThemeDescription="Bratatouille Forest"\n'+''.join(f'{k}={v if isinstance(v,int) or k=="Look" else chr(34)+v+chr(34)}\n' for k,v in opts.items()))
for state,bg in [('A',s),('I',b)]:
 for name in ['close','maximize','restore','minimize']:
  pts=set()
  for y in range(10,24):
   for x in range(8,22):
    if (name=='close' and (abs(x-8-(y-10))<=1 or abs(x-21+(y-10))<=1)) or (name in ('maximize','restore') and (x in (8,21) or y in (10,23))) or (name=='minimize' and y in (21,22)):
     pts.add((x,y));pts.add((x,y+34))
  xpm(p/(name+state+'.xpm'),30,68,bg,f,pts)
for name,bg in [('taskbarbg',s),('taskbuttonbg',s),('taskbuttonactive',a),('taskbuttonminimized',b),('toolbuttonbg',s)]:
 xpm(p/'taskbar'/(name+'.xpm'),4,42,bg,f)
for name,bg in [('menubg',b),('menusel',a),('menusep',s)]:
 xpm(p/(name+'.xpm'),4,4,bg,f)
PY
rsvg-convert -h 32 -a assets/bratatouille-symbol.svg > "$theme/taskbar/start.png"
test -s "$theme/taskbar/start.png"
printf 'Theme="BratatouilleForest/default.theme"\n' > "$ice/theme"
echo "Forest instalado. Backup: $backup"
