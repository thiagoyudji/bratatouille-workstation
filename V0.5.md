# Bratatouille Workstation v0.5 — Signature Edition

Debian 13 + IceWM. Versao experimental.

## Primeira clonagem (usuario normal)

```bash
cd ~
git clone -b v0.5 https://github.com/thiagoyudji/bratatouille-workstation.git
cd bratatouille-workstation
```

## Atualizar maquina existente

```bash
cd ~/bratatouille-workstation
git fetch origin
git switch v0.5
git pull --ff-only
bash install.sh
```

## Preparar maquina nova Debian 13

```bash
bash install.sh --fresh
```

O modo fresh instala a base e aplica a personalizacao ao usuario que iniciou o comando. Requer sudo. O modo padrao preserva a base existente e nao instala pacotes. Ambos verificam os arquivos antes de executar. Nao execute bootstrap.sh ou upgrade-v5.sh diretamente no fluxo normal.

Reabra a sessao ou reinicie. Valide tema, atalhos, rede e memoria. Rollback de interface: bash rollback-v5.sh CAMINHO_DO_BACKUP. Nao reverte pacotes do bootstrap. Boot, logo no menu e validacao em hardware pendentes. Nao use /tmp.
