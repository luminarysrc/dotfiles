#!/usr/bin/env bash
# Btrfs snapshots: hourly for /home, before/after every dnf transaction for /, old ones cleaned up.
# Run: sudo bash system/snapper-setup.sh      (safe to re-run)
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
ok() { printf '\e[32m[ok]\e[0m %s\n' "$*"; }

dnf -y install snapper libdnf5-plugin-actions >/dev/null

for c in root home; do
  [ -f /etc/snapper/configs/$c ] || snapper -c $c create-config "$( [ $c = root ] && echo / || echo /home )"
done

# / : no hourly snapshots (dnf pre/post pairs cover system changes); keep the last 10 pairs.
snapper -c root set-config TIMELINE_CREATE=no TIMELINE_CLEANUP=yes TIMELINE_LIMIT_HOURLY=0 TIMELINE_LIMIT_DAILY=0 \
  TIMELINE_LIMIT_WEEKLY=0 TIMELINE_LIMIT_MONTHLY=0 TIMELINE_LIMIT_YEARLY=0 NUMBER_CLEANUP=yes NUMBER_LIMIT=10 NUMBER_LIMIT_IMPORTANT=5 \
  SPACE_LIMIT=0.2 FREE_LIMIT=0.2
# /home : hourly, keep 6 hourly + 7 daily + 2 weekly; nothing older.
snapper -c home set-config TIMELINE_CREATE=yes TIMELINE_CLEANUP=yes TIMELINE_LIMIT_HOURLY=6 \
  TIMELINE_LIMIT_DAILY=7 TIMELINE_LIMIT_WEEKLY=2 TIMELINE_LIMIT_MONTHLY=0 TIMELINE_LIMIT_YEARLY=0 \
  NUMBER_CLEANUP=yes NUMBER_LIMIT=10 SPACE_LIMIT=0.2 FREE_LIMIT=0.2
# Let the owner list/compare snapshots without sudo.
snapper -c root set-config ALLOW_USERS="$SUDO_USER" SYNC_ACL=yes
snapper -c home set-config ALLOW_USERS="$SUDO_USER" SYNC_ACL=yes
ok "snapper configs"

systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
systemctl start snapper-cleanup.service || true
ok "timeline + cleanup timers on (cleanup ran once now)"

# dnf5: pre/post snapshot of / around every transaction, labelled with the dnf command line.
mkdir -p /etc/dnf/libdnf5-plugins/actions.d
cat > /etc/dnf/libdnf5-plugins/actions.d/snapper.actions <<'EOF'
# Get snapshot description
pre_transaction::::/usr/bin/sh -c echo\ "tmp.cmd=$(ps\ -o\ command\ --no-headers\ -p\ '${pid}')"
# Create pre snapshot and remember its number
pre_transaction::::/usr/bin/sh -c echo\ "tmp.snapper_pre_number=$(snapper\ create\ -t\ pre\ -c\ number\ -p\ -d\ '${tmp.cmd}')"
# Create the matching post snapshot, then clear the variables
post_transaction::::/usr/bin/sh -c [\ -n\ "${tmp.snapper_pre_number}"\ ]\ &&\ snapper\ create\ -t\ post\ --pre-number\ "${tmp.snapper_pre_number}"\ -c\ number\ -d\ "${tmp.cmd}"\ ;\ echo\ tmp.snapper_pre_number\ ;\ echo\ tmp.cmd
EOF
ok "dnf hook"

# Test: a harmless reinstall must produce a pre/post pair.
before=$(snapper -c root --csvout list --columns number | tail -1)
dnf -y reinstall snapper >/dev/null
after=$(snapper -c root --csvout list --columns number | tail -1)
if [ "$after" != "$before" ]; then ok "dnf created snapshots (last #$after)"; else echo "[!!] no snapshot from dnf — check /etc/dnf/libdnf5-plugins/actions.d/snapper.actions"; fi
snapper -c root list | tail -3
echo "Undo a dnf change:  sudo snapper -c root undochange <pre>..<post>"
