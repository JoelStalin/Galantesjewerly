#!/bin/bash
# Network watchdog for galantes-prod-vm.
# After a GCP host maintenance event, systemd-networkd may fail the DHCP renewal
# ("ens4: Could not set DHCPv4 address ... Failed") and never retry: the VM stays offline.
# Escalation: 2 failures -> reconfigure ens4, 4 -> restart networkd, 6 (~12 min) -> reboot.
STATE=/run/galantes-net-watchdog.fails
if curl -sf -m 5 -H 'Metadata-Flavor: Google' http://169.254.169.254/computeMetadata/v1/instance/id >/dev/null \
   || curl -sf -m 5 -o /dev/null https://1.1.1.1; then echo 0 > $STATE; exit 0; fi
n=$(( $(cat $STATE 2>/dev/null || echo 0) + 1 )); echo $n > $STATE
logger -t net-watchdog "no network (failure $n)"
if   [ $n -ge 6 ]; then logger -t net-watchdog "rebooting VM"; systemctl reboot
elif [ $n -ge 4 ]; then systemctl restart systemd-networkd
elif [ $n -ge 2 ]; then networkctl reconfigure ens4; fi
