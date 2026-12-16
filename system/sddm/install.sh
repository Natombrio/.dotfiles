#!/bin/sh
# Copies the SDDM config and theme into place (needs root).
# SDDM can't read symlinks into $HOME, so these are copied, not stowed.
set -eu
cd "$(dirname "$0")"
sudo install -Dm644 -t /etc/sddm.conf.d sddm.conf.d/*.conf
sudo rm -rf /usr/share/sddm/themes/black-gray
sudo cp -r themes/black-gray /usr/share/sddm/themes/
sudo chown -R root:root /usr/share/sddm/themes/black-gray
echo "Installed. Preview: sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/black-gray"
