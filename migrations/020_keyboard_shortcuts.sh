#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -d "$ice"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/batch.XXXXXX")
echo "Backup: $backup"
for p in "$ice/keys" "$ice/preferences" "$ice/prefoverride"; do [[ ! -e "$p" ]] || cp -a "$p" "$backup/"; done
python3 - "$ice" <<'PY'
from pathlib import Path
import re,sys,shutil
ice=Path(sys.argv[1])
prefs={"ModSuperIsCtrlAlt":"0","Win95Keys":"1","KeySysShowDesktop":'"Super+d"',"KeySysMinimizeAll":'"Super+m"',"KeySysAddressBar":'"Super+r"',"KeyWinMaximize":'"Super+Up"',"KeyWinRestore":'"Super+Down"',"KeySysWindowList":'"Ctrl+Shift+Esc"',"EnableAddressBar":"1"}
for name in ("preferences","prefoverride"):
 p=ice/name
 lines=p.read_text().splitlines() if p.exists() else []
 lines=[l for l in lines if not any(re.match(r"^\s*"+k+r"\s*=",l) for k in prefs)]
 p.write_text("\n".join(lines+[f"{k}={v}" for k,v in prefs.items()])+"\n")
keys={"Super+e":"pcmanfm","Super+b":"firefox-esr"}
if shutil.which("xflock4"): keys["Super+l"]="xflock4"
elif shutil.which("xscreensaver-command"): keys["Super+l"]="xscreensaver-command -lock"
if shutil.which("scrot"): keys["Print"]="scrot"
p=ice/"keys"
lines=p.read_text().splitlines() if p.exists() else []
lines=[l for l in lines if not any(re.match(r'^\s*key\s+"'+re.escape(k)+'"',l,re.I) for k in keys)]
p.write_text("\n".join(lines+[f'key "{k}" {v}' for k,v in keys.items()])+"\n")
PY
