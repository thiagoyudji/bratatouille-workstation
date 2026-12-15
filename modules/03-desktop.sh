#!/usr/bin/env bash
DESKTOP="$USER_HOME/Desktop"
ICEWM="$USER_HOME/.icewm"
mkdir -p "$DESKTOP" "$ICEWM"
backup_file "$ICEWM/startup"
cat > "$ICEWM/startup" <<'STARTUP'
#!/bin/sh
# Inicia icones e area de trabalho, sem duplicar processos.
pgrep -u "$(id -u)" -x pcmanfm >/dev/null 2>&1 || pcmanfm --desktop &
# So exibe indicador se NetworkManager ja estiver ativo.
if command -v nm-applet >/dev/null 2>&1 && systemctl is-active --quiet NetworkManager; then
  pgrep -u "$(id -u)" -x nm-applet >/dev/null 2>&1 || nm-applet &
fi
STARTUP
chmod 755 "$ICEWM/startup"
if [[ ! -e "$ICEWM/preferences" ]]; then
  cat > "$ICEWM/preferences" <<'PREFS'
TaskBarShowWorkspaces=0
TaskBarShowCPUStatus=0
TaskBarShowMEMStatus=0
TaskBarShowNetStatus=0
TaskBarShowMailboxStatus=0
TaskBarShowClock=1
TaskBarShowShowDesktopButton=1
PREFS
fi
chown -R "$TARGET_USER:$TARGET_GROUP" "$ICEWM" "$DESKTOP"
