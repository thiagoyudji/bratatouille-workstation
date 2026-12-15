#!/bin/bash
set -Eeuo pipefail
test -s config/clock/conky.conf
sudo apt-get install -y --no-install-recommends conky-std
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
conf="$HOME/.config/bratatouille/clock.conf"
backup=$(mktemp -d "$HOME/bratatouille-clock-backup.XXXXXX")
for p in "$ice/startup" "$conf"; do
 if [[ -e "$p" ]]; then cp -a --parents "$p" "$backup"; fi
done
mkdir -p "$ice" "$(dirname "$conf")"
install -m 644 config/clock/conky.conf "$conf"
if [[ ! -f "$ice/startup" ]]; then printf '#!/bin/sh\n' > "$ice/startup"; fi
if ! grep -Fq '# bratatouille-clock' "$ice/startup"; then
 cat >> "$ice/startup" <<'EOF'

# bratatouille-clock
conky -c "$HOME/.config/bratatouille/clock.conf" -d
EOF
fi
chmod u+x "$ice/startup"
echo "Relogio instalado. Backup: $backup"
