#!/bin/bash
set -Eeuo pipefail
command -v xterm >/dev/null
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -f "$ice/menu"
dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
target="$dir/bratatouille-terminal.desktop"
root="$HOME/.local/state/bratatouille-workstation/backups/admin"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/user-terminal.XXXXXX")
cp -a "$ice/menu" "$backup/menu"
[[ ! -e "$target" ]] || cp -a "$target" "$backup/"
mkdir -p "$dir"
python3 - "$ice/menu" "$target" <<'PY'
from pathlib import Path
import sys
menu,target=map(Path,sys.argv[1:])
lines=menu.read_text().splitlines()
entry=' prog "Terminal" utilities-terminal xterm -bg "#151A15" -fg "#EAE5D9" -fa "DejaVu Sans Mono" -fs 11'
lines=[line for line in lines if line.strip()!=entry.strip()]
idx=next((i for i,line in enumerate(lines) if line.startswith('menu "Ferramentas" ')),None)
if idx is None:
    raise SystemExit("Menu Ferramentas ausente; nenhuma alteracao aplicada")
lines.insert(idx+1,entry)
target.write_text('[Desktop Entry]\nType=Application\nName=Terminal\nExec=xterm -bg "#151A15" -fg "#EAE5D9" -fa "DejaVu Sans Mono" -fs 11\nIcon=utilities-terminal\nTerminal=false\nCategories=System;TerminalEmulator;\n')
menu.write_text('\n'.join(lines)+'\n')
assert menu.read_text().count(entry)==1
PY
echo "Terminal normal instalado. Backup: $backup"
