#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
mode=${1:---update}
case "$mode" in --update|--fresh) ;; *) echo 'Uso: bash install.sh [--update|--fresh]'; exit 2;; esac
. /etc/os-release
[[ $ID == debian && $VERSION_ID == 13 ]] || { echo 'Requer Debian 13'; exit 1; }
for f in bootstrap.sh upgrade-v5.sh rollback-v5.sh modules/{01-system,02-performance,03-desktop,04-apps,05-browser,06-network,07-boot,08-security,09-branding}.sh; do
 test -s "$f" || { echo "Arquivo ausente: $f"; exit 1; }
 bash -n "$f"
done
for f in assets/{wallpaper,wallpaper-v3,bratatouille-symbol}.svg assets/icons/{drive,envio,trello,whatsapp}.svg; do test -s "$f" || { echo "Arquivo ausente: $f"; exit 1; }; done
if (( EUID == 0 )); then
 user=${SUDO_USER:-}
 [[ -n "$user" && "$user" != root ]] || { echo 'Execute a partir do usuario da estacao'; exit 1; }
else
 user=$(id -un)
fi
if [[ "$mode" == --fresh ]]; then
 if (( EUID == 0 )); then bash bootstrap.sh; else sudo bash bootstrap.sh; fi
fi
for cmd in icewm pcmanfm firefox-esr; do command -v "$cmd" >/dev/null || { echo "Falta $cmd. Para maquina nova: bash install.sh --fresh"; exit 1; }; done
if (( EUID == 0 )); then
 runuser -u "$user" -- bash "$PWD/upgrade-v5.sh"
else
 bash upgrade-v5.sh
fi
echo 'Bratatouille v0.5 concluida. Reinicie ou reabra a sessao.'
