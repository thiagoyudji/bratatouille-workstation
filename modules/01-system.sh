#!/usr/bin/env bash
apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates curl xserver-xorg icewm lightdm lightdm-gtk-greeter \
  pcmanfm xterm dbus-x11 firefox-esr firefox-esr-l10n-pt-br \
  adwaita-icon-theme librsvg2-common fonts-dejavu-core xdg-utils
