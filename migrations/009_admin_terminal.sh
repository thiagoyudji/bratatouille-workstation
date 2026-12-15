#!/bin/bash
set -Eeuo pipefail
sudo apt-get install -y --no-install-recommends xterm
dir="$HOME/.local/share/applications"
mkdir -p "$dir"
target="$dir/bratatouille-admin.desktop"
backup_root="$HOME/.local/state/bratatouille-workstation/backups/admin"
mkdir -p -m 700 "$backup_root"
backup=$(mktemp -d "$backup_root/launcher.XXXXXX")
[[ ! -e "$target" ]] || cp -a "$target" "$backup/"
cat > "$target" <<'EOF'
[Desktop Entry]
Type=Application
Name=Terminal administrativo
Comment=Terminal com autenticacao sudo
Exec=xterm -bg "#151A15" -fg "#EAE5D9" -fa "DejaVu Sans Mono" -fs 11 -e sudo -i
Icon=utilities-terminal
Terminal=false
Categories=System;Settings;
EOF
test -s "$target"
