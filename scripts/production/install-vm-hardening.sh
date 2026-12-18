#!/usr/bin/env bash
# Installs the VM protections from infra/systemd. Idempotent. Run with sudo on galantes-prod-vm.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$REPO/infra/systemd"

for f in /run/systemd/network/10-netplan-*.network; do
  d="/etc/systemd/network/$(basename "$f").d"
  install -D -m 644 "$SRC/90-keep-config.conf" "$d/90-keep-config.conf"
done
networkctl reload

install -m 755 "$SRC/galantes-net-watchdog.sh" /usr/local/sbin/galantes-net-watchdog.sh
install -m 644 "$SRC/galantes-net-watchdog.service" /etc/systemd/system/
install -m 644 "$SRC/galantes-net-watchdog.timer" /etc/systemd/system/
chmod 755 "$REPO/scripts/production/remove-orphan-containers.sh"
install -m 644 "$SRC/galantes-jewelry.service" /etc/systemd/system/

systemctl daemon-reload
systemctl enable --now galantes-net-watchdog.timer
systemctl enable galantes-jewelry.service
echo "OK: keep-config, watchdog and galantes-jewelry.service installed"
