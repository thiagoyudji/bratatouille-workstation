#!/bin/bash
set -euo pipefail
[[ $EUID != 0 && $# == 1 ]] || { echo 'bash rollback-v5.sh ~/bratatouille-v5-backup.XXXXXX'; exit 1; }
b=$(realpath "$1")
[[ $b == "$HOME"/bratatouille-v5-backup.* && -f "$b/paths" ]]
while IFS= read -r p; do
 [[ $p == "$HOME/"* && $p != "$HOME/" ]]
 if [[ -e "$b$p" || -L "$b$p" ]]; then
  rm -rf -- "$p"
  cp -a "$b$p" "$p"
 elif [[ -f "$b/absent" ]] && grep -Fxq "$p" "$b/absent"; then
  rm -rf -- "$p"
 else echo "Backup incompleto: $p"; exit 1; fi
done < "$b/paths"
echo 'Restaurado. Reabra a sessao.'
