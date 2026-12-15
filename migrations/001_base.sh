#!/bin/bash
set -euo pipefail
if [[ "$BRATAS_MODE" == fresh ]]; then sudo bash bootstrap.sh; else
 for cmd in icewm pcmanfm firefox-esr xdg-mime; do command -v "$cmd" >/dev/null || { echo "Missing $cmd; use --fresh"; exit 1; }; done
fi
