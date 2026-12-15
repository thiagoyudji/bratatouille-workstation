#!/bin/bash
set -Eeuo pipefail
cd "$(dirname "$0")"
[[ $EUID == 0 && -n ${SUDO_USER:-} && $SUDO_USER != root ]] || { echo 'Use sudo bash upgrade-v4.sh'; exit 1; }
. /etc/os-release
[[ $ID == debian && $VERSION_ID == 13 ]]
u=$SUDO_USER
h=$(getent passwd "$u" | cut -d: -f6)
g=$(id -gn "$u")
[[ -d "$h/.icewm" && -d "$h/Desktop" ]]
for m in 01-system 02-performance 03-desktop 04-apps 05-browser 06-network 07-boot 08-security 09-branding; do
  test -s "modules/$m.sh"; bash -n "modules/$m.sh"
done
for f in assets/wallpaper.svg assets/wallpaper-v3.svg assets/bratatouille-symbol.svg assets/icons/{drive,envio,trello,whatsapp}.svg; do test -s "$f"; done
b=$(mktemp -d /var/backups/bratas-v4.XXXXXX)
chmod 700 "$b"
paths=("$h/.icewm/menu" "$h/.icewm/toolbar" "$h/.icewm/preferences" "$h/Desktop/Email.desktop" "$h/Desktop/Arquivos.desktop" /etc/apt/apt.conf.d/52bratas-security)
for p in "${paths[@]}"; do
  if [[ -e "$p" || -L "$p" ]]; then cp -a --parents "$p" "$b"; else printf '%s\n' "$p" >> "$b/absent"; fi
done
printf '%s\n' "${paths[@]}" > "$b/paths"
echo "Backup: $b"
trap 'echo "Falha; backup em $b. Consulte rollback-v4.sh." >&2' ERR
apt-get update
apt-get install -y --no-install-recommends unattended-upgrades alsa-utils
asuser(){ runuser -u "$u" -- "$@"; }
asuser tee "$h/.icewm/menu" >/dev/null <<'EOF'
prog "WhatsApp" /usr/local/share/bratatouille-workstation/icons/whatsapp.svg firefox-esr --new-tab https://web.whatsapp.com/
prog "Trello" /usr/local/share/bratatouille-workstation/icons/trello.svg firefox-esr --new-tab https://trello.com/
prog "Google Drive" /usr/local/share/bratatouille-workstation/icons/drive.svg firefox-esr --new-tab https://drive.google.com/
prog "Melhor Envio" /usr/local/share/bratatouille-workstation/icons/envio.svg firefox-esr --new-tab https://melhorenvio.com.br/
prog "E-mail" mail-message-new firefox-esr --new-tab https://mail.google.com/
prog "Navegador" firefox-esr firefox-esr
prog "Arquivos" system-file-manager pcmanfm
separator
menu "Sistema" preferences-system {
 prog "Volume" audio-volume-high xterm -e alsamixer
 prog "Terminal" utilities-terminal xterm
}
EOF
asuser tee "$h/.icewm/toolbar" >/dev/null <<'EOF'
prog "Arquivos" system-file-manager pcmanfm
prog "Navegador" firefox-esr firefox-esr
EOF
asuser touch "$h/.icewm/preferences"
for key in TaskBarShowWorkspaces TaskBarShowCPUStatus TaskBarShowMEMStatus TaskBarShowNetStatus TaskBarShowMailboxStatus; do
 asuser sed -i "/^[[:space:]]*$key[[:space:]]*=/d" "$h/.icewm/preferences"
 echo "$key=0" | asuser tee -a "$h/.icewm/preferences" >/dev/null
done
asuser tee "$h/Desktop/Email.desktop" >/dev/null <<'EOF'
[Desktop Entry]
Type=Application
Name=E-mail
Exec=firefox-esr --new-tab https://mail.google.com/
Icon=mail-message-new
Terminal=false
EOF
asuser tee "$h/Desktop/Arquivos.desktop" >/dev/null <<'EOF'
[Desktop Entry]
Type=Application
Name=Arquivos
Exec=pcmanfm
Icon=system-file-manager
Terminal=false
EOF
asuser chmod +x "$h/Desktop/Email.desktop" "$h/Desktop/Arquivos.desktop"
cat > /etc/apt/apt.conf.d/52bratas-security <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
Unattended-Upgrade::Automatic-Reboot "false";
EOF
systemctl enable --now apt-daily.timer apt-daily-upgrade.timer
echo "v0.4 aplicada. Backup: $b. Reinicie quando puder."
