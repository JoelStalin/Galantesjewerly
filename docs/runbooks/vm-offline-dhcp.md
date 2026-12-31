# Runbook: galantes-prod-vm offline (Cloudflare 530 / error 1033)

## Symptom
- galantesjewelry.com returns 530 / error 1033 (tunnel disconnected).
- SSH to the VM times out; the serial console shows `network is unreachable`.

## Cause (2026-11-13 and 2026-12-11 incidents)
After a GCP host maintenance event (`migrateOnHostMaintenance`), systemd-networkd failed the
DHCP renewal (`ens4: Could not set DHCPv4 address: Connection timed out` -> `ens4: Failed`)
and never retried. Without a network, chromium in `galantes_whatsapp_browser` grew until it
was OOM-killed (the container had been created with a manual `docker run`, without the compose limit).

## Protections (`scripts/production/install-vm-hardening.sh`)
- `KeepConfiguration=dhcp` on ens4: keeps the IP if a renewal fails.
- `galantes-net-watchdog.timer`: every 2 min; reconfigures ens4, restarts networkd and, as a last resort, reboots. Logs: `journalctl -t net-watchdog`.
- `galantes-jewelry.service` removes `galantes_*` containers created outside compose before `compose up`.
- GCP Monitoring: uptime check `galantes-home` + email alert after 10 min down.

## Manual recovery
```bash
gcloud compute instances get-serial-port-output galantes-prod-vm --zone us-central1-a | tail -50
gcloud compute instances reset galantes-prod-vm --zone us-central1-a
```
