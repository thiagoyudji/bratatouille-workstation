#!/usr/bin/env bash
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if (( EUID != 0 )); then echo "Execute: sudo bash install.sh" >&2; exit 1; fi
. /etc/os-release
if [[ "$ID" != "debian" || "$VERSION_ID" != "13" ]]; then
  echo "Este instalador requer Debian 13." >&2; exit 1
fi
TARGET_USER="${SUDO_USER:-}"
if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]] || ! id "$TARGET_USER" >/dev/null 2>&1; then
  echo "Execute a partir de seu usuario normal usando sudo." >&2; exit 1
fi
USER_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
TARGET_GROUP="$(id -gn "$TARGET_USER")"
BACKUP_DIR="/var/backups/bratatouille-workstation/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
log() { printf '\n[Bratatouille] %s\n' "$*"; }
backup_file() {
  local path="$1"
  if [[ -e "$path" ]]; then
    mkdir -p "$BACKUP_DIR$(dirname "$path")"
    cp -a "$path" "$BACKUP_DIR$path"
  fi
}
trap 'echo "Erro na linha $LINENO. Instalacao interrompida; verifique a mensagem acima." >&2' ERR
for module in 01-system 02-performance 03-desktop 04-apps 05-browser 06-network 07-boot 08-security; do
  log "Executando $module"
  # shellcheck disable=SC1090
  source "$BASE_DIR/modules/$module.sh"
done
log "Instalacao concluida. Backups: $BACKUP_DIR"
log "Reinicie quando desejar: sudo reboot"
