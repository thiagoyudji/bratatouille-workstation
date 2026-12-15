#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -s "$ice/theme"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/taskbar-contrast.XXXXXX")
python3 - "$ice" "$backup" <<'PY'
from pathlib import Path
import re,sys,shutil
ice,backup=map(Path,sys.argv[1:])
match=re.search(r'^\s*Theme\s*=\s*"([^"]+)"', (ice/'theme').read_text(),re.M)
if not match:
    raise SystemExit('Cannot identify active theme')
theme=(ice/'themes'/match.group(1)).resolve()
if not theme.is_relative_to((ice/'themes').resolve()) or not theme.is_file():
    raise SystemExit('Active user theme unavailable')
settings={'ColorNormalTaskBarApp':'#303B2E','ColorActiveTaskBarApp':'#414B36','ColorMinimizedTaskBarApp':'#303B2E','ColorNormalTaskBarAppText':'#EAE5D9','ColorActiveTaskBarAppText':'#EAE5D9','ColorMinimizedTaskBarAppText':'#EAE5D9'}
for p in (theme,ice/'preferences',ice/'prefoverride'):
    if p.exists():
        shutil.copy2(p,backup/('active.theme' if p==theme else p.name))
    lines=p.read_text().splitlines() if p.exists() else []
    lines=[l for l in lines if not any(re.match(r'^\s*'+k+r'\s*=',l) for k in settings)]
    p.write_text('\n'.join(lines+[f'{k}="{v}"' for k,v in settings.items()])+'\n')
PY
echo "Backup: $backup"
