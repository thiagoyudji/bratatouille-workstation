#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -d "$ice"
native=/usr/share/icewm/preferences
test -r "$native"
grep -Eq '^[[:space:]#]*TimeFormat[[:space:]]*=' "$native"
grep -Eq '^[[:space:]#]*DateFormat[[:space:]]*=' "$native"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/clock.XXXXXX")
for p in "$ice/preferences" "$ice/prefoverride"; do
 [[ ! -e "$p" ]] || cp -a "$p" "$backup/"
done
python3 - "$ice" <<'PY'
from pathlib import Path
import re,sys
ice=Path(sys.argv[1])
settings={'TimeFormat':'"%H:%M %d/%m/%Y"','DateFormat':'"%A, %d/%m/%Y"'}
for name in ('preferences','prefoverride'):
    p=ice/name
    lines=p.read_text().splitlines() if p.exists() else []
    lines=[l for l in lines if not any(re.match(r'^\s*'+k+r'\s*=',l) for k in settings)]
    p.write_text('\n'.join(lines+[f'{k}={v}' for k,v in settings.items()])+'\n')
PY
echo "Backup: $backup"
