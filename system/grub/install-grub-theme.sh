#!/usr/bin/env bash
# Install the Caelestia GRUB theme (graphical menu, 1920x1080, Google Sans Flex).
# Run: sudo bash system/grub/install-grub-theme.sh
# Undo: sudo cp /etc/default/grub.pre-caelestia /etc/default/grub && sudo grub2-mkconfig -o /boot/grub2/grub.cfg
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"

rm -rf /boot/grub2/themes/caelestia
mkdir -p /boot/grub2/themes
cp -r "$HERE/caelestia" /boot/grub2/themes/
restorecon -R /boot/grub2/themes 2>/dev/null || true

[ -f /etc/default/grub.pre-caelestia ] || cp /etc/default/grub /etc/default/grub.pre-caelestia
set_key() {   # set_key KEY VALUE  (replace or append in /etc/default/grub)
  if grep -q "^$1=" /etc/default/grub; then sed -i "s|^$1=.*|$1=\"$2\"|" /etc/default/grub
  else echo "$1=\"$2\"" >> /etc/default/grub; fi
}
set_key GRUB_TERMINAL_OUTPUT gfxterm
set_key GRUB_GFXMODE "1920x1080,auto"
set_key GRUB_GFXPAYLOAD_LINUX keep
set_key GRUB_THEME /boot/grub2/themes/caelestia/theme.txt
set_key GRUB_FONT /boot/grub2/themes/caelestia/gsf-16.pf2

grub2-mkconfig -o /boot/grub2/grub.cfg
grep -q 'caelestia/theme.txt' /boot/grub2/grub.cfg && echo "[ok] GRUB theme active (shows whenever the menu appears; hold Shift/Esc at boot to see it)."
