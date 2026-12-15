#!/bin/bash
set -Eeuo pipefail
[[ $EUID != 0 ]] || { echo 'Execute sem sudo.'; exit 1; }
cd "$(dirname "$0")"
. /etc/os-release
[[ $ID == debian && $VERSION_ID == 13 ]]
command -v icewm >/dev/null
command -v pcmanfm >/dev/null
command -v firefox-esr >/dev/null
for f in assets/bratatouille-symbol.svg assets/icons/{drive,trello,envio}.svg; do test -s "$f"; done
ice="${XDG_CONFIG_HOME:-$HOME/.config}/icewm"
[[ ! -d "$HOME/.icewm" || -d "$ice" ]] || ice="$HOME/.icewm"
desktop=$(xdg-user-dir DESKTOP 2>/dev/null || true)
desktop=${desktop:-$HOME/Desktop}
[[ -d "$desktop" && "$desktop" != "$HOME" ]] || desktop="$HOME/Desktop"
mkdir -p "$ice" "$desktop"
backup=$(mktemp -d "$HOME/bratatouille-v5-backup.XXXXXX")
chmod 700 "$backup"
paths=("$ice/preferences" "$ice/theme" "$ice/menu" "$ice/toolbar" "$ice/themes/Bratatouille" "$HOME/.local/share/bratatouille-v5")
for name in WhatsApp Trello Drive MelhorEnvio Navegador Email Arquivos; do paths+=("$desktop/$name.desktop"); done
for p in "${paths[@]}"; do
 if [[ -e "$p" || -L "$p" ]]; then cp -a --parents "$p" "$backup"; else printf '%s\n' "$p" >> "$backup/absent"; fi
done
printf '%s\n' "${paths[@]}" > "$backup/paths"
echo "Backup: $backup"
trap 'echo "Falha. Backup: $backup" >&2' ERR
theme="$ice/themes/Bratatouille"
icons="$HOME/.local/share/bratatouille-v5"
mkdir -p "$theme" "$icons"
cp assets/bratatouille-symbol.svg "$icons/logo.svg"
cp assets/icons/{drive,trello,envio}.svg "$icons/"
cat > "$icons/whatsapp.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><circle cx="48" cy="48" r="44" fill="#25D366"/><path d="M24 73l4-15a27 27 0 1 1 11 11z" fill="none" stroke="#fff" stroke-width="5" stroke-linejoin="round"/><path d="M37 33c-5 1-6 6-3 13 5 11 15 17 23 17 5 0 8-4 8-7l-10-5-5 5c-6-3-10-7-13-13l4-4z" fill="#fff"/></svg>
SVG
cat > "$theme/default.theme" <<'THEME'
ThemeDescription="Bratatouille Signature"
Look=flat
TitleBarHeight=32
BorderSizeX=3
BorderSizeY=3
DlgBorderSizeX=3
DlgBorderSizeY=3
TitleButtonsLeft="s"
TitleButtonsRight="mix"
ColorActiveTitleBar="#414B36"
ColorActiveTitleBarText="#FFFFFF"
ColorNormalTitleBar="#333630"
ColorNormalTitleBarText="#EAE5D9"
ColorActiveBorder="#414B36"
ColorNormalBorder="#333630"
ColorTaskBar="#EAE5D9"
ColorNormalTaskBarApp="#EAE5D9"
ColorNormalTaskBarAppText="#22241F"
ColorActiveTaskBarApp="#414B36"
ColorActiveTaskBarAppText="#FFFFFF"
ColorMinimizedTaskBarApp="#D8D4C8"
ColorMinimizedTaskBarAppText="#22241F"
ColorNormalMenu="#F4F0E6"
ColorNormalMenuItemText="#22241F"
ColorActiveMenuItem="#414B36"
ColorActiveMenuItemText="#FFFFFF"
TitleFontNameXft="DejaVu Sans:size=11:bold"
MenuFontNameXft="DejaVu Sans:size=11"
NormalTaskBarFontNameXft="DejaVu Sans:size=10"
ActiveTaskBarFontNameXft="DejaVu Sans:size=10:bold"
THEME
printf 'Theme="Bratatouille/default.theme"\n' > "$ice/theme"
touch "$ice/preferences"
pref(){ sed -i "/^[[:space:]]*$1[[:space:]]*=/d" "$ice/preferences"; printf '%s=%s\n' "$1" "$2" >> "$ice/preferences"; }
pref TaskBarIconSize 32
pref TaskBarShowWorkspaces 0
pref TaskBarShowCPUStatus 0
pref TaskBarShowMEMStatus 0
pref TaskBarShowNetStatus 0
pref TaskBarShowMailboxStatus 0
pref TaskBarShowShowDesktopButton 0
pref TaskBarShowClock 1
pref TaskBarShowAPMStatus 1
pref TaskBarShowStartMenu 1
pref TimeFormat '"%H:%M"'
cat > "$ice/menu" <<EOF
prog "WhatsApp" "$icons/whatsapp.svg" firefox-esr --new-tab https://web.whatsapp.com/
prog "Trello" "$icons/trello.svg" firefox-esr --new-tab https://trello.com/
prog "Google Drive" "$icons/drive.svg" firefox-esr --new-tab https://drive.google.com/
prog "Melhor Envio" "$icons/envio.svg" firefox-esr --new-tab https://melhorenvio.com.br/
prog "E-mail" mail-message-new firefox-esr --new-tab https://mail.google.com/
separator
prog "Navegador" firefox-esr firefox-esr
prog "Arquivos" system-file-manager pcmanfm
menu "Sistema" preferences-system {
 prog "Volume" audio-volume-high xterm -e alsamixer
 prog "Terminal" utilities-terminal xterm
}
EOF
cat > "$ice/toolbar" <<'EOF'
prog "Arquivos" system-file-manager pcmanfm
prog "Navegador" firefox-esr firefox-esr
EOF
link(){ cat > "$desktop/$1.desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Link
Name=$2
URL=$3
Icon=$4
EOF
chmod 644 "$desktop/$1.desktop"
}
link WhatsApp WhatsApp https://web.whatsapp.com/ "$icons/whatsapp.svg"
link Trello Trello https://trello.com/ "$icons/trello.svg"
link Drive 'Google Drive' https://drive.google.com/ "$icons/drive.svg"
link MelhorEnvio 'Melhor Envio' https://melhorenvio.com.br/ "$icons/envio.svg"
link Email 'E-mail' https://mail.google.com/ mail-message-new
app(){ cat > "$desktop/$1.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$2
Exec=$3
Icon=$4
Terminal=false
EOF
chmod 644 "$desktop/$1.desktop"
}
app Navegador Navegador firefox-esr firefox-esr
app Arquivos Arquivos pcmanfm system-file-manager
echo "v0.5 aplicada. Saia e entre na sessao ou reinicie. Backup: $backup"
