#!/bin/bash
set -Eeuo pipefail
command -v pcmanfm >/dev/null
command -v conky >/dev/null
command -v rsvg-convert >/dev/null
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
conf="$HOME/.config/bratatouille/clock.conf"
root="$HOME/.local/state/bratatouille-workstation/backups/desktop"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/clock.XXXXXX")
for p in "$conf" "$ice/startup" "$HOME/.config/pcmanfm"; do
 [[ ! -e "$p" ]] || cp -a --parents "$p" "$backup"
done
mkdir -p "$(dirname "$conf")"
python3 - "$conf" <<'PY'
import sys,json
from pathlib import Path
c=json.loads(Path("design/forest-v1.json").read_text())["colors"]
Path(sys.argv[1]).write_text("""conky.config = {
 update_interval=60, double_buffer=true, own_window=true,
 own_window_type='normal', own_window_transparent=false,
 own_window_colour='%s',
 own_window_hints='undecorated,below,sticky,skip_taskbar,skip_pager',
 alignment='middle_middle', minimum_width=260, minimum_height=240,
 use_xft=true, draw_shades=false, draw_outline=false, draw_borders=false,
};
conky.text=[[
${alignc}${font DejaVu Sans:bold:size=84}${color %s}${time %%H}
${alignc}${color %s}${time %%M}
${alignc}${font DejaVu Sans:size=12}${color %s}${time %%a • %%d %%b}
]];
""" % tuple(c[k].lstrip('#') for k in ('background','textPrimary','accent','textSecondary')))
PY
wall="$HOME/.config/bratatouille/forest.png"
python3 - "$wall" <<'PY'
import sys,json,struct,zlib
from pathlib import Path
c=json.loads(Path("design/forest-v1.json").read_text())["colors"]["background"]
rgb=bytes.fromhex(c[1:])
def chunk(t,d): return struct.pack(">I",len(d))+t+d+struct.pack(">I",zlib.crc32(t+d)&0xffffffff)
Path(sys.argv[1]).write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack(">IIBBBBB",16,16,8,2,0,0,0))+chunk(b'IDAT',zlib.compress((b'\0'+rgb*16)*16))+chunk(b'IEND',b''))
PY
if [[ -n ${DISPLAY:-} ]]; then
 pcmanfm --set-wallpaper="$wall" --wallpaper-mode=stretch
else
 echo "Sessao grafica necessaria para aplicar wallpaper" >&2
 exit 1
fi
test -s "$conf"
echo "Relogio e fundo atualizados. Reabra a sessao. Backup: $backup"
