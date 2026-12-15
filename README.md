# Bratatouille Workstation

Debian 13 + IceWM minimalista para Lenovo Yoga 300, Celeron N2840, 2 GB de RAM e eMMC de 32 GB.

## Versoes

- **master**: v0.2 estavel para teste no Lenovo.
- **v0.3**: versao em preparacao, com simbolo da panela sem o lettering, wallpaper e tela de login.

A v0.3 esta em uma branch separada para evitar que o comando `git pull` no Lenovo atualize a v0.2 por acidente.

## Instalacao v0.2 no Lenovo

```bash
cd /tmp/bratatouille-workstation
git pull --ff-only
sudo bash install.sh
sudo reboot
```

## O que a v0.3 acrescenta

- Simbolo da panela em SVG vetorial a partir da marca enviada; sem o texto manuscrito.
- Wallpaper escuro estatico e simples, aplicado pelo PCManFM.
- Fundo de login LightDM com a mesma identidade.
- Nada de compositor, animacoes ou novos servicos em segundo plano.
- Preserva Firefox, ZRAM, Wi-Fi, sessao do usuario e boot.
- Backup de arquivos de configuracao substituidos.

**Importante:** o logo aparece na tela de login e area de trabalho; a tela grafica **durante o boot (Plymouth)** nao e instalada automaticamente nesta versao. Antes disso precisamos validar a compatibilidade com video UEFI e o eMMC desta maquina.

## Atualizacao v0.3 — somente apos liberacao

```bash
cd /tmp/bratatouille-workstation
git fetch origin v0.3
git switch -c v0.3 --track origin/v0.3
sudo bash install.sh
```

A v0.3 ainda precisa ser validada no Lenovo. Nenhum arquivo de segredo deve ser enviado ao repositorio.
