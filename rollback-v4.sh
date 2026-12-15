#!/bin/bash
set -euo pipefail
[[ $EUID == 0 && $# == 1 ]] || { echo 'sudo bash rollback-v4.sh /var/backups/bratas-v4.XXXXXX'; exit 1; }
b=$(realpath "$1")
[[ $b == /var/backups/bratas-v4.* && -f "$b/paths" && $(stat -c %u "$b") == 0 ]]
while IFS= read -r p; do
  [[ $p == /* && $p != / ]]
  if [[ -e "$b$p" || -L "$b$p" ]]; then cp -a --remove-destination "$b$p" "$p"
  elif [[ -f "$b/absent" ]] && grep -Fxq "$p" "$b/absent"; then rm -f -- "$p"
  else echo "Backup incompleto: $p"; exit 1; fi
done < "$b/paths"
echo 'Configuracoes restauradas. Pacotes e timers APT permanecem instalados/ativos.'
