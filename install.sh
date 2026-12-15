#!/bin/bash
set -euo pipefail
cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
command -v python3 >/dev/null || { echo "Instale python3 antes de continuar."; exit 1; }
exec python3 main.py "$@"
