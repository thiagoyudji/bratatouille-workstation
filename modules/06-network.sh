#!/usr/bin/env bash
# Instala a interface grafica, sem reconfigurar a rede ja funcionando.
# Ativar NetworkManager sem conferir o ifupdown poderia derrubar o Wi-Fi.
apt-get install -y --no-install-recommends network-manager-gnome
log "Configuracao de rede preservada; nenhuma interface foi migrada automaticamente."
