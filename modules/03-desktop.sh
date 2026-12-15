#!/usr/bin/env bash
DESKTOP="$USER_HOME/Desktop"
ICEWM="$USER_HOME/.icewm"
ASSETS="/usr/local/share/bratatouille-workstation"
mkdir -p "$DESKTOP" "$ICEWM" "$ASSETS" "$USER_HOME/.config/pcmanfm/default"
install -m 644 "$BASE_DIR/assets/wallpaper.svg" "$ASSETS/wallpaper.svg"
# IceWM e simples; nao instala compositor nem outra interface.
backup_file "$ICEWM/startup"
cat > "$ICEWM/startup" <<'STARTUP'
#!/bin/sh
# IceWM executa este arquivo como usuario da sessao.
pgrep -u "$(id -u)" -x pcmanfm >/dev/null 2>&1 || pcmanfm --desktop &
if command -v nm-applet >/dev/null 2>&1 && systemctl is-active --quiet NetworkManager; then
  pgrep -u "$(id -u)" -x nm-applet >/dev/null 2>&1 || nm-applet &
fi
STARTUP
chmod 755 "$ICEWM/startup"
backup_file "$ICEWM/preferences"
# Escreve apenas opcoes conhecidas, mantendo o restante das preferencias.
touch "$ICEWM/preferences"
set_pref() {
  local key="$1" value="$2" file="$ICEWM/preferences"
  sed -i "/^[[:space:]]*#*[[:space:]]*$key[[:space:]]*=/d" "$file"
  printf '%s=%s\n' "$key" "$value" >> "$file"
}
set_pref TaskBarShowWorkspaces 0
set_pref TaskBarShowCPUStatus 0
set_pref TaskBarShowMEMStatus 0
set_pref TaskBarShowNetStatus 0
set_pref TaskBarShowMailboxStatus 0
set_pref TaskBarShowClock 1
set_pref TaskBarShowShowDesktopButton 1
# PCManFM salva papel de parede e preferencias neste arquivo.
PCMANFM_CONF="$USER_HOME/.config/pcmanfm/default/desktop-items-0.conf"
backup_file "$PCMANFM_CONF"
if [[ ! -f "$PCMANFM_CONF" ]]; then
  cat > "$PCMANFM_CONF" <<'PREF'
[*]
wallpaper_mode=fit
wallpaper_common=1
desktop_bg=#20352b
desktop_fg=#ffffff
desktop_shadow=#000000
show_documents=0
show_trash=0
show_mounts=0
PREF
fi
# Troca somente valores administrados por este instalador no perfil existente.
for key in wallpaper_mode wallpaper_common wallpaper desktop_bg desktop_fg desktop_shadow; do
  sed -i "/^$key=/d" "$PCMANFM_CONF"
done
cat >> "$PCMANFM_CONF" <<PREF
wallpaper_mode=fit
wallpaper_common=1
wallpaper=$ASSETS/wallpaper.svg
desktop_bg=#20352b
desktop_fg=#ffffff
desktop_shadow=#000000
PREF
chown -R "$TARGET_USER:$TARGET_GROUP" "$ICEWM" "$DESKTOP" "$USER_HOME/.config/pcmanfm/default"
log "Area de trabalho configurada. Reabra a sessao para aplicar."
