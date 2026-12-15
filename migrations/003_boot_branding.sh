#!/bin/bash
set -Eeuo pipefail
trap 'echo "Boot migration: falha na linha $LINENO: $BASH_COMMAND" >&2' ERR
# Run only on the supported Debian GRUB boot path.
[[ -f /etc/default/grub && -d /etc/default/grub.d ]] || { echo 'GRUB nao suportado; boot preservado.'; exit 1; }
sudo -v
for cmd in update-grub update-initramfs; do
 sudo sh -c 'command -v "$1" >/dev/null' sh "$cmd" || { echo "Comando administrativo ausente: $cmd" >&2; exit 1; }
done
for f in assets/plymouth/bratatouille.{plymouth,script} assets/bratatouille-symbol.svg; do test -s "$f"; done
sudo apt-get update
sudo apt-get install -y --no-install-recommends plymouth plymouth-themes librsvg2-bin
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
rsvg-convert -h 180 -a assets/bratatouille-symbol.svg > "$tmp/logo.png"
test -s "$tmp/logo.png"
backup=$(sudo mktemp -d /var/backups/bratatouille-boot.XXXXXX)
sudo chmod 700 "$backup"
sudo plymouth-set-default-theme | sudo tee "$backup/previous-theme" >/dev/null
for p in /etc/default/grub.d/90-bratatouille.cfg /usr/share/plymouth/themes/bratatouille; do
 if sudo test -e "$p"; then sudo cp -a --parents "$p" "$backup"; fi
done
echo "Backup boot: $backup"
sudo install -d -m 755 /usr/share/plymouth/themes/bratatouille
sudo install -m 644 assets/plymouth/bratatouille.{plymouth,script} "$tmp/logo.png" /usr/share/plymouth/themes/bratatouille/
printf '%s\n' 'GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT splash"' | sudo tee /etc/default/grub.d/90-bratatouille.cfg >/dev/null
sudo plymouth-set-default-theme bratatouille
sudo update-initramfs -u -k all
sudo update-grub
echo 'Boot Bratatouille configurado. Reinicie quando desejar.'
