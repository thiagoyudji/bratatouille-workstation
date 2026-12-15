# Bratatouille Workstation

Debian 13 + IceWM minimalista para Lenovo Yoga 300, Celeron N2840, 2 GB de RAM e eMMC de 32 GB.

## Estado

**v0.2 — personalizacao visual e correcao de atalhos.** O papel de parede e os icones SVG sao ilustracoes locais leves, nao logos oficiais. Nao usamos um ambiente grafico completo nem compositor.

## Atualizar no Lenovo (instalacao anterior)

Abra um terminal e execute **um comando por vez**:

```bash
cd /tmp/bratatouille-workstation
git pull --ff-only
sudo bash install.sh
```

Se a pasta nao existir:

```bash
cd /tmp
git clone https://github.com/thiagoyudji/bratatouille-workstation.git
cd bratatouille-workstation
sudo bash install.sh
```

Ao finalizar:

```bash
sudo reboot
```

**Nao use `curl ... | bash`.** Revise o conteudo antes de executar. Ainda requer validacao no equipamento real.

## O que a v0.2 faz

- Aplica papel de parede verde Bratatouille via PCManFM.
- Substitui os cinco atalhos gerenciados pelo projeto, corrigindo o WhatsApp que aparecia como arquivo generico.
- Usa icones vetoriais leves e um so perfil do Firefox ESR.
- Reduz indicadores tecnicos da barra IceWM.
- Preserva cookies, logins, historico e cache do navegador.
- Mantem ZRAM atual, particionamento, Wi-Fi, contas e boot.
- Faz backups dos arquivos substituidos em `/var/backups/bratatouille-workstation/`.

## Estrutura

- `install.sh`: orquestra os modulos.
- `modules/01-system.sh`: base grafica e Firefox ESR.
- `modules/02-performance.sh`: ZRAM.
- `modules/03-desktop.sh`: PCManFM, papel de parede e barra.
- `modules/04-apps.sh`: atalhos da area de trabalho.
- `modules/05-browser.sh`: preservacao do Firefox.
- `modules/06-network.sh`: utilitarios de rede, sem migracao de interface.
- `modules/07-boot.sh`: boot inalterado.
- `modules/08-security.sh`: pacote de seguranca.

## Futuras melhorias

Login grafico e boot, seguranca para operacoes financeiras, controles de volume/energia e teste com WhatsApp/Trello autenticados. Nao ativar automaticamente login para usuarios compartilhados sem revisar os riscos. Nao armazenar credenciais neste repositorio.
