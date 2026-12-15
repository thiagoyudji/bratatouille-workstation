#!/usr/bin/env bash
apt-get install -y --no-install-recommends unattended-upgrades
# Nao modifica login, privilegios, firewall nem politicas de sessoes.
log "Atualizacoes de seguranca disponiveis; politicas existentes preservadas."
