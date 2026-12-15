#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
source="$ice/themes/BratatouillePower"
theme="$ice/themes/BratatouilleFlat"
icons="$HOME/.local/share/bratatouille-v5"
test -f "$source/default.theme"
test -f "$icons/folder.svg"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/taskbar.XXXXXX")
for p in "$ice/theme" "$ice/preferences" "$ice/prefoverride" "$ice/menu" "$ice/toolbar" "$theme"; do
 [[ ! -e "$p" ]] || cp -a --parents "$p" "$backup"
done
mkdir -p "$theme"
cp -a "$source/." "$theme/"
python3 - "$ice" "$theme" "$icons" <<'PY'
import re,sys
from pathlib import Path
ice,theme,icons=map(Path,sys.argv[1:])
def update(p,values):
    old=p.read_text() if p.exists() else ""
    lines=[line for line in old.splitlines() if not any(re.match(r"^\s*"+re.escape(k)+r"\s*=",line) for k in values)]
    p.write_text("\n".join(lines+[f"{k}={v}" for k,v in values.items()])+"\n")
colors={"ColorDefaultTaskBar":"#303B2E","ColorNormalTaskBarApp":"#303B2E","ColorNormalTaskBarAppText":"#EAE5D9","ColorActiveTaskBarApp":"#899574","ColorActiveTaskBarAppText":"#151A15","ColorMinimizedTaskBarApp":"#202820","ColorMinimizedTaskBarAppText":"#EAE5D9","ColorNormalMenu":"#202820","ColorNormalMenuItemText":"#EAE5D9","ColorActiveMenuItem":"#899574","ColorActiveMenuItemText":"#151A15","ColorClock":"#303B2E","ColorClockText":"#EAE5D9"}
update(ice/"prefoverride",{k:f'"{v}"' for k,v in colors.items()})
update(ice/"preferences",{"TaskBarShowAPMStatus":1,"TaskBarShowAPMAuto":1,"TaskBarShowAPMGraph":0,"TaskBarShowAPMTime":0,"TaskBarShowNetStatus":0,"TaskBarShowWindowListMenu":0,"TaskBarShowWorkspaces":0,"TaskBarShowCPUStatus":0,"TaskBarShowMEMStatus":0,"TaskBarShowMailboxStatus":0,"TaskBarEnableSystemTray":1,"TaskBarClockLeds":0})
# Use X11 rgb notation to avoid ambiguity in theme color parsing.
for p in (theme/"taskbar").glob("*.xpm"):
    p.write_text(p.read_text().replace("#303B2E","rgb:30/3B/2E").replace("#899574","rgb:89/95/74").replace("#202820","rgb:20/28/20").replace("#EAE5D9","rgb:EA/E5/D9"))
menu=[]
for line in Path("config/apps.tsv").read_text().splitlines():
    if not line.strip(): continue
    _,name,url,icon=line.split("|")
    menu.append(f'prog "{name}" "{icons/icon}" firefox-esr --new-tab {url}')
menu += ["separator",'prog "Navegador" firefox-esr firefox-esr',f'prog "Arquivos" "{icons/"folder.svg"}" pcmanfm','menu "Configurações" preferences-system {',' prog "Rede" network-wireless nm-connection-editor',' prog "Volume" audio-volume-high xterm -e alsamixer',' prog "Terminal administrativo" utilities-terminal xterm -bg "#151A15" -fg "#EAE5D9" -e sudo -i','}']
(ice/"menu").write_text("\n".join(menu)+"\n")
(ice/"toolbar").write_text(f'prog "Arquivos" "{icons/"folder.svg"}" pcmanfm\nprog "Navegador" firefox-esr firefox-esr\n')
PY
printf 'Theme="BratatouilleFlat/default.theme"\n' > "$ice/theme"
echo "Barra e menu atualizados. Reabra a sessao. Backup: $backup"
