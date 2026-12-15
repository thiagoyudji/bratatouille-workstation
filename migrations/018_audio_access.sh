#!/bin/bash
set -Eeuo pipefail
command -v xterm >/dev/null
command -v alsamixer >/dev/null
command -v rsvg-convert >/dev/null
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -f "$ice/toolbar"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/audio.XXXXXX")
cp -a "$ice/toolbar" "$backup/toolbar"
dir="$HOME/.local/share/bratatouille-018"
mkdir -p "$dir"
cat > "$dir/volume.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g fill="none" stroke="#EAE5D9" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 9h4l5-4v14l-5-4H3z"/><path d="M15 9a4 4 0 0 1 0 6M18 6a8 8 0 0 1 0 12"/></g></svg>
SVG
rsvg-convert -w 24 -h 24 "$dir/volume.svg" > "$dir/volume.png"
python3 - "$ice/toolbar" "$dir/volume.png" <<'PY'
from pathlib import Path
import sys
p,icon=map(Path,sys.argv[1:])
entry=f'prog "Volume" "{icon}" xterm -bg "#151A15" -fg "#EAE5D9" -e alsamixer'
lines=[line for line in p.read_text().splitlines() if not line.startswith('prog "Volume" ')]
p.write_text('\n'.join(lines+[entry])+'\n')
assert p.read_text().count(entry)==1
PY
echo "Atalho de volume instalado. Backup: $backup"
