#!/bin/bash
set -Eeuo pipefail
command -v pavucontrol >/dev/null
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -d "$ice"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/graphical-volume.XXXXXX")
for name in toolbar menu; do
 [[ ! -f "$ice/$name" ]] || cp -a "$ice/$name" "$backup/"
done
python3 - "$ice" <<'PY'
from pathlib import Path
import re,sys
ice=Path(sys.argv[1])
for name in ('toolbar','menu'):
    p=ice/name
    if not p.exists():
        continue
    lines=p.read_text().splitlines()
    result=[]
    for line in lines:
        if re.match(r'^\s*prog\s+"Volume"\s+',line):
            match=re.match(r'^(\s*prog\s+"Volume"\s+(?:"[^"]+"|\S+))\s+',line)
            if match:
                line=match.group(1)+' pavucontrol'
        result.append(line)
    p.write_text('\n'.join(result)+'\n')
PY
echo "Controle gráfico de volume configurado. Backup: $backup"
