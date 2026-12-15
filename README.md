# Bratatouille Workstation v0.5 (experimental)

Debian 13 + IceWM. Clone in ~/bratatouille-workstation. Run as normal user.

Existing machine:
```bash
git pull --ff-only
bash install.sh --dry-run
bash install.sh
```

New Debian 13 machine: bash install.sh --fresh (requires python3 and sudo).
Status: bash install.sh --status.

Migrations are discovered automatically and recorded per user in ~/.local/state/bratatouille-workstation/journal.json after success. 001 adopts existing installations by checking required commands (not a full audit) or provisions fresh machines; 002 applies Signature; 003 configures Plymouth on GRUB. No persistent Python process. Never edit applied migrations; append new ones. Current checksum covers migration scripts, not referenced assets/helpers. Do not use multiple users to provision the same machine yet.

Boot recovery: at GRUB edit the boot entry and remove splash for a one-time boot. For permanent recovery remove /etc/default/grub.d/90-bratatouille.cfg (or restore previous copy from printed backup), restore previous Plymouth theme using sudo plymouth-set-default-theme THEME, then sudo update-initramfs -u -k all and sudo update-grub. Backups do not uninstall packages. No automatic rollback. Hardware/VM testing pending. Do not delete journal to force reruns.
