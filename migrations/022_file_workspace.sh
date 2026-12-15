#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
test -d "$ice"
root="$HOME/.local/state/bratatouille-workstation/backups/visual"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/batch.XXXXXX")
echo "Backup: $backup"
command -v xdg-user-dir >/dev/null
for p in "$HOME/.hidden" "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.gtkrc-2.0"; do [[ ! -e "$p" ]] || cp -a --parents "$p" "$backup"; done
for kind in DESKTOP DOCUMENTS DOWNLOAD PICTURES; do
 p=$(xdg-user-dir "$kind")
 case "$p" in "$HOME/"*) mkdir -p "$p";; *) echo "Preservando pasta externa: $p";; esac
done
python3 - <<'PY'
from pathlib import Path
import configparser
home=Path.home()
p=home/".hidden"
lines=p.read_text().splitlines() if p.exists() else []
if "bratatouille-workstation" not in lines: lines.append("bratatouille-workstation")
p.write_text("\n".join(lines)+"\n")
p=home/".config/gtk-3.0/settings.ini"
p.parent.mkdir(parents=True,exist_ok=True)
c=configparser.ConfigParser(interpolation=None)
c.read(p)
if not c.has_section("Settings"): c.add_section("Settings")
c["Settings"]["gtk-font-name"]="DejaVu Sans 10"
c["Settings"]["gtk-theme-name"]="Adwaita"
c["Settings"]["gtk-application-prefer-dark-theme"]="true"
with p.open("w") as f: c.write(f)
PY
