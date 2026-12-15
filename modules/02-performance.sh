#!/usr/bin/env bash
apt-get install -y --no-install-recommends zram-tools
# Se a ZRAM ja foi configurada manualmente, nao sobrescreva.
if [[ ! -e /etc/default/zramswap ]]; then
  cat > /etc/default/zramswap <<'ZRAM'
ALGO=lz4
PERCENT=50
PRIORITY=100
ZRAM
fi
if systemctl list-unit-files zramswap.service --no-legend | grep -q '^zramswap.service'; then
  systemctl enable zramswap.service >/dev/null 2>&1 || true
  systemctl restart zramswap.service || log "Aviso: confira o servico zramswap."
fi
