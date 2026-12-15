#!/usr/bin/env bash
# v0.3: marca discreta, sem compositor, animacoes nem novo daemon.
ASSETS="/usr/local/share/bratatouille-workstation"
install -d -m 755 "$ASSETS" /usr/share/backgrounds
install -m 644 "$BASE_DIR/assets/bratatouille-symbol.svg" "$ASSETS/logo.svg"
install -m 644 "$BASE_DIR/assets/wallpaper-v3.svg" "$ASSETS/wallpaper-v3.svg"
install -m 644 "$BASE_DIR/assets/wallpaper-v3.svg" /usr/share/backgrounds/bratatouille-workstation.svg
# Preserva configuracao PCManFM e altera so o wallpaper gerenciado.
PREF="$USER_HOME/.config/pcmanfm/default/desktop-items-0.conf"
mkdir -p "$(dirname "$PREF")"
backup_file "$PREF"
touch "$PREF"
sed -i '/^wallpaper=/d;/^wallpaper_mode=/d;/^wallpaper_common=/d' "$PREF"
printf '\nwallpaper_mode=fit\nwallpaper_common=1\nwallpaper=%s\n' "$ASSETS/wallpaper-v3.svg" >> "$PREF"
chown "$TARGET_USER:$TARGET_GROUP" "$PREF"
# Fundo leve para a tela de login. LightDM nao deve ser reiniciado no meio da instalacao.
if [[ -f /etc/lightdm/lightdm-gtk-greeter.conf ]]; then
  CONF=/etc/lightdm/lightdm-gtk-greeter.conf
  backup_file "$CONF"
  # Evita modificar outros grupos da configuracao: adiciona valores no grupo greeter.
  if grep -q '^\[greeter\]' "$CONF"; then
    if grep -Eq '^[[:space:]]*background[[:space:]]*=' "$CONF"; then
      sed -i "s|^[[:space:]]*background[[:space:]]*=.*|background=/usr/share/backgrounds/bratatouille-workstation.svg|" "$CONF"
    else
      sed -i '/^\[greeter\]/a background=/usr/share/backgrounds/bratatouille-workstation.svg' "$CONF"
    fi
  else
    printf '\n[greeter]\nbackground=/usr/share/backgrounds/bratatouille-workstation.svg\n' >> "$CONF"
  fi
  log "Fundo de login configurado, valido na proxima inicializacao."
else
  log "LightDM GTK greeter nao encontrado; fundo da tela de login nao alterado."
fi
log "Marca da panela instalada sem alterar a inicializacao do kernel."
