#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -d "$ice"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/batch.XXXXXX")
echo "Backup: $backup"
for p in "$ice/preferences" "$ice/prefoverride" "$ice/menu" "$ice/toolbar"; do [[ ! -e "$p" ]] || cp -a "$p" "$backup/"; done
python3 - "$ice" <<'PY'
from pathlib import Path
import sys,re
ice=Path(sys.argv[1])
prefs={"TaskbarButtonWidthDivisor":"6","ShowEllipsis":"1","TaskBarShowShowDesktopButton":"1","ColorActiveTaskBarApp":'"#899574"',"ColorActiveTaskBarAppText":'"#151A15"',"ColorNormalTaskBarAppText":'"#EAE5D9"',"ColorDefaultTaskBar":'"#303B2E"'}
for name in ("preferences","prefoverride"):
 p=ice/name
 lines=p.read_text().splitlines() if p.exists() else []
 lines=[l for l in lines if not any(re.match(r"^\s*"+k+r"\s*=",l) for k in prefs)]
 p.write_text("\n".join(lines+[f"{k}={v}" for k,v in prefs.items()])+"\n")
p=ice/"menu"
s=p.read_text()
for name,icon in {"Terminal":"utilities-terminal","Rede":"network-wireless","Volume":"audio-volume-high","Terminal administrativo":"utilities-terminal"}.items():
 s=re.sub(r'(?m)^(\s*prog "'+re.escape(name)+r'")\s+(?:"[^"]*"|\S+)',lambda m:m[1]+" "+icon,s)
p.write_text(s)
PY
