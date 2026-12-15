# Bratatouille Workstation

Estacao de trabalho web para **Debian 13 + IceWM**, projetada para o Lenovo Yoga 300 (Celeron N2840, 2 GB RAM, 32 GB eMMC).

## Objetivo

Poucos processos em segundo plano e acesso facil a WhatsApp Web, Trello, Google Drive, Melhor Envio e navegador. Os atalhos **nao** deixam os sites abertos ate que o usuario clique. Todos usam o perfil existente do Firefox ESR.

## Instalacao no Lenovo

Abra o terminal do IceWM e execute, um comando por vez:

```bash
sudo apt update
sudo apt install -y git
cd /tmp
git clone https://github.com/thiagoyudji/bratatouille-workstation.git
cd bratatouille-workstation
sudo bash install.sh
```

Quando terminar, execute `sudo reboot`.

**Nao execute automaticamente codigo de um repositório que voce nao conferiu.** Este script ainda precisa ser testado diretamente no Lenovo. Ele nao formata o disco, nao apaga o Firefox e tenta preservar as configuracoes existentes. Os backups de arquivos substituidos ficam em `/var/backups/bratatouille-workstation/`.

## Modulos

| Arquivo | Responsabilidade |
| --- | --- |
| `modules/01-system.sh` | Base grafica, IceWM, LightDM e Firefox ESR |
| `modules/02-performance.sh` | Instalar ZRAM preservando a configuracao existente |
| `modules/03-desktop.sh` | PCManFM na inicializacao e preferencias basicas |
| `modules/04-apps.sh` | Criar atalhos sem duplicar aplicativos |
| `modules/05-browser.sh` | Preservar o perfil do Firefox e as sessoes |
| `modules/06-network.sh` | Adicionar utilitario grafico, sem migrar Wi-Fi |
| `modules/07-boot.sh` | Preservar UEFI e GRUB por enquanto |
| `modules/08-security.sh` | Pacote de atualizacoes de seguranca |

## Proximas etapas

- Personalizacao visual Bratatouille (tema, papel de parede e icones oficiais).
- Verificar se NetworkManager pode gerenciar o Wi-Fi antes de alterar a rede.
- Medir CPU e memoria com WhatsApp e Trello autenticados.
- Avaliar inicializacao mais amigavel, sem ocultar erros importantes.
- Configurar contas operacionais e permissões antes de uso com banco.

**Status:** primeira versao conservadora; nao promete boot personalizado, login automatico nem limpeza de cache. Nenhuma senha ou token deve ser publicada aqui.
