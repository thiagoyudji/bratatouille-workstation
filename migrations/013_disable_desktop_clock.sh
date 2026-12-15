#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
startup="$ice/startup"
root="$HOME/.local/state/bratatouille-workstation/backups/desktop"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/disable-clock.XXXXXX")
if [[ -f "$startup" ]]; then
 cp -a "$startup" "$backup/"
 python3 - "$startup" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
managed='conky -c "$HOME/.config/bratatouille/clock.conf" -d'
lines=p.read_text().splitlines(keepends=True)
p.write_text(''.join(line for line in lines if line.strip() not in (managed, '# bratatouille-clock')))
assert managed not in p.read_text()
PY
fi
python3 - <<'PY'
import os, signal
from pathlib import Path
target=str(Path.home()/".config/bratatouille/clock.conf").encode()
for p in Path("/proc").iterdir():
    if not p.name.isdigit():
        continue
    try:
        if p.stat().st_uid != os.getuid():
            continue
        args=(p/"cmdline").read_bytes().split(b"\0")
        if args and Path(os.fsdecode(args[0])).name == "conky" and target in args:
            os.kill(int(p.name),signal.SIGTERM)
    except (FileNotFoundError, ProcessLookupError, PermissionError):
        continue
PY
echo "Relogio central desativado. Backup: $backup"
