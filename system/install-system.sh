#!/usr/bin/env bash
# Root-level part of the setup (Fedora 45 KDE + Caelestia, AMD CPU + NVIDIA desktop).
# Run: sudo bash system/install-system.sh     then reboot. Safe to re-run.
set -uo pipefail
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
ok()  { printf '\e[32m[ok]\e[0m %s\n' "$*"; }
bad() { printf '\e[31m[!!]\e[0m %s\n' "$*"; }

# zram swap 12 GB (zstd compresses ~3.5:1 here)
printf '[zram0]\nzram-size = 12288\ncompression-algorithm = zstd\n' > /etc/systemd/zram-generator.conf
printf 'vm.swappiness = 120\n' > /etc/sysctl.d/99-zram-swappiness.conf
ok "zram 12 GB, swappiness 120 (after reboot)"

# inotify: Fedora's 128 instances runs out with IDEs + Quickshell + KDE (watches are fine)
printf 'fs.inotify.max_user_instances = 1024\n' > /etc/sysctl.d/99-inotify.conf
sysctl -q --system && ok "inotify instances 1024"

# Services that do nothing on a bare-metal AMD desktop without LVM/RAID/iSCSI/modem
for s in qemu-guest-agent vboxservice vmtoolsd vgauthd intel_lpmd thermald nvidia-powerd \
         livesys livesys-late plasma-setup iscsi-onboot iscsi-starter stratisd mdmonitor \
         lvm2-monitor ModemManager abrtd abrt-journal-core abrt-oops abrt-vmcore abrt-xorg \
         NetworkManager-wait-online; do
  systemctl disable --now "$s.service" &>/dev/null
done
systemctl disable --now docker.service libvirtd.service virtqemud.service &>/dev/null
systemctl enable docker.socket virtqemud.socket &>/dev/null
ok "services trimmed; docker/libvirt socket-activated"

# Repos + packages: CachyOS kernel, quickshell, KWin effects, Klassy
for r in bieszczaders/kernel-cachyos errornointernet/quickshell matinlotfali/KDE-Rounded-Corners \
         infinality/kwin-effects-better-blur-dx errornointernet/klassy; do dnf -y copr enable "$r" >/dev/null; done
dnf -y install kernel-cachyos kernel-cachyos-devel-matched quickshell-git \
  kwin-effect-roundcorners kwin-effects-better-blur-dx klassy && ok "packages" || bad "package install"

# Boot splash: Caelestia logo where the firmware logo sits (needs BIOS "Full Screen LOGO Show" on)
rm -rf /usr/share/plymouth/themes/caelestia
cp -r "$HERE/plymouth/caelestia" /usr/share/plymouth/themes/
restorecon -R /usr/share/plymouth/themes/caelestia 2>/dev/null
plymouth-set-default-theme -R caelestia && ok "boot splash"

# GRUB theme
bash "$HERE/grub/install-grub-theme.sh"

# Snapshots
bash "$HERE/snapper-setup.sh"
echo "Reboot to finish."
