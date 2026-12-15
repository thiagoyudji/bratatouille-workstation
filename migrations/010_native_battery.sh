#!/bin/bash
set -Eeuo pipefail
ice="${ICEWM_PRIVCFG:-${XDG_CONFIG_HOME:-$HOME/.config}/icewm}"
[[ -n ${ICEWM_PRIVCFG:-} || -d "$ice" || ! -d "$HOME/.icewm" ]] || ice="$HOME/.icewm"
source_theme="$ice/themes/BratatouilleForest"
theme="$ice/themes/BratatouillePower"
test -f "$source_theme/default.theme"
root="$HOME/.local/state/bratatouille-workstation/backups/power"
mkdir -p -m 700 "$root"
backup=$(mktemp -d "$root/native.XXXXXX")
for p in "$ice/preferences" "$ice/theme" "$theme"; do
 if [[ -e "$p" ]]; then cp -a --parents "$p" "$backup"; fi
done
mkdir -p "$theme"
cp -a "$source_theme/." "$theme/"
python3 - "$ice" "$theme" <<'PY'
import re,sys
from pathlib import Path
ice,theme=map(Path,sys.argv[1:])
def update(p,values):
    old=p.read_text() if p.exists() else ""
    lines=[line for line in old.splitlines() if not any(re.match(r"^\s*"+re.escape(k)+r"\s*=",line) for k in values)]
    p.write_text("\n".join(lines+[f"{k}={v}" for k,v in values.items()])+"\n")
update(ice/"preferences",{"TaskBarShowAPMAuto":1,"TaskBarShowAPMStatus":0,"TaskBarShowAPMGraph":1,"TaskBarShowAPMTime":0,"TaskBarApmGraphWidth":48,"TaskBarClockLeds":0,"TimeFormat":'"%H:%M"'})
update(theme/"default.theme",{"ColorApm":'"#303B2E"',"ColorApmText":'"#EAE5D9"',"ColorApmBattery":'"#899574"',"ColorApmLine":'"#83B58B"',"ColorApmGraphBg":'"#151A15"'})
PY
printf 'Theme="BratatouillePower/default.theme"\n' > "$ice/theme"
echo "Indicador nativo configurado. Backup: $backup"
