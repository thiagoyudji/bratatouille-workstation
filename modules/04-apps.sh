#!/usr/bin/env bash
DESKTOP="$USER_HOME/Desktop"
mkdir -p "$DESKTOP"
shortcut() {
  local file="$1" label="$2" url="$3" icon="$4"
  local dest="$DESKTOP/$file.desktop"
  [[ ! -e "$dest" ]] || return 0
  cat > "$dest" <<ENTRY
[Desktop Entry]
Version=1.0
Type=Application
Name=$label
Exec=firefox-esr --new-tab $url
Icon=$icon
Terminal=false
Categories=Network;
ENTRY
  chmod 755 "$dest"
}
shortcut WhatsApp WhatsApp https://web.whatsapp.com/ internet-chat
shortcut Trello Trello https://trello.com/ applications-office
shortcut Drive 'Google Drive' https://drive.google.com/ folder-remote
shortcut MelhorEnvio 'Melhor Envio' https://melhorenvio.com.br/ internet-web-browser
if [[ ! -e "$DESKTOP/Navegador.desktop" ]]; then
  cat > "$DESKTOP/Navegador.desktop" <<'ENTRY'
[Desktop Entry]
Version=1.0
Type=Application
Name=Navegador
Exec=firefox-esr
Icon=firefox-esr
Terminal=false
Categories=Network;
ENTRY
  chmod 755 "$DESKTOP/Navegador.desktop"
fi
chown -R "$TARGET_USER:$TARGET_GROUP" "$DESKTOP"
