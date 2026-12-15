#!/bin/bash
set -Eeuo pipefail
export HOME=$(mktemp -d)
export XDG_CONFIG_HOME="$HOME/.config"
export ICEWM_PRIVCFG="$XDG_CONFIG_HOME/icewm"
mkdir -p "$ICEWM_PRIVCFG"
bash migrations/006_design_system.sh
icewm >"$HOME/icewm.log" 2>&1 &
wm=$!
trap 'kill "$wm" 2>/dev/null || true; cat "$HOME/icewm.log"; rm -rf "$HOME"' EXIT
sleep 2
kill -0 "$wm"
xterm -title BratatouilleSmoke &
id=$(timeout 15 xdotool search --sync --onlyvisible --name BratatouilleSmoke | head -1)
xdotool windowactivate --sync "$id"
xdotool windowminimize "$id"
xdotool windowmap "$id"
xdotool windowactivate --sync "$id"
xdotool key alt+F4
sleep 1
if xdotool search --onlyvisible --name BratatouilleSmoke; then exit 1; fi
kill -0 "$wm"
