#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -f "$ice/menu"
command -v rsvg-convert >/dev/null
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/menu-icons.XXXXXX")
cp -a "$ice/menu" "$backup/menu"
dir="$HOME/.local/share/bratatouille-027"
mkdir -p "$dir"
python3 - "$ice/menu" "$dir" <<'PY'
from pathlib import Path
import re,sys,subprocess
menu,icons=map(Path,sys.argv[1:])
shapes={'Terminal':'<rect x="3" y="5" width="18" height="14" rx="2"/><path d="m6 9 4 3-4 3m7 0h4"/>','Rede':'<path d="M3 9a14 14 0 0 1 18 0M6 12a9 9 0 0 1 12 0m-9 3a4 4 0 0 1 6 0m-3 3h.01"/>','Volume':'<path d="M3 9h4l5-4v14l-5-4H3zM15 9a4 4 0 0 1 0 6m3-9a8 8 0 0 1 0 12"/>','Terminal administrativo':'<path d="M12 3l8 3v6c0 4-4 7-8 9-4-2-8-5-8-9V6zM9 12l2 2 4-4"/>'}
lines=menu.read_text().splitlines()
for i,(label,shape) in enumerate(shapes.items()):
    svg=icons/f'icon-{i}.svg'
    png=icons/f'icon-{i}.png'
    svg.write_text('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#EAE5D9" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'+shape+'</g></svg>')
    subprocess.run(['rsvg-convert','-w','24','-h','24','-o',str(png),str(svg)],check=True)
    pattern=r'^(\s*prog\s+"'+re.escape(label)+r'"\s+)(?:"[^"]+"|\S+)(\s+.*)$'
    lines=[re.sub(pattern,lambda m:m[1]+'"'+str(png)+'"'+m[2],line) for line in lines]
menu.write_text('\n'.join(lines)+'\n')
PY
echo "Backup: $backup"
