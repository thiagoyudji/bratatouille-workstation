#!/usr/bin/env bash
DESKTOP="$USER_HOME/Desktop"
ASSETS="/usr/local/share/bratatouille-workstation/icons"
mkdir -p "$DESKTOP" "$ASSETS"
install -m 644 "$BASE_DIR"/assets/icons/*.svg "$ASSETS/"
shortcut() {
  local file="$1" name="$2" url="$3" icon="$4" dest="$DESKTOP/$1.desktop"
  backup_file "$dest"
  cat > "$dest" <<ENTRY
[Desktop Entry]
Version=1.0
Type=Application
Name=$name
Comment=Abrir $name no Firefox
Exec=firefox-esr --new-tab $url
Icon=$ASSETS/$icon.svg
Terminal=false
StartupNotify=true
Categories=Network;
ENTRY
  chmod 755 "$dest"
}
shortcut WhatsApp WhatsApp https://web.whatsapp.com/ whatsapp
shortcut Trello Trello https://trello.com/ trello
shortcut Drive 'Google Drive' https://drive.google.com/ drive
shortcut MelhorEnvio 'Melhor Envio' https://melhorenvio.com.br/ envio
backup_file "$DESKTOP/Navegador.desktop"
cat > "$DESKTOP/Navegador.desktop" <<'ENTRY'
[Desktop Entry]
Version=1.0
Type=Application
Name=Navegador
Comment=Abrir Firefox ESR
Exec=firefox-esr
Icon=firefox-esr
Terminal=false
StartupNotify=true
Categories=Network;
ENTRY
chmod 755 "$DESKTOP/Navegador.desktop"
# Nao cria atalhos bancarios nem troca enderecos internos sem validacao.
chown -R "$TARGET_USER:$TARGET_GROUP" "$DESKTOP"
log "Atalhos corrigidos; todos compartilham o mesmo perfil Firefox."
