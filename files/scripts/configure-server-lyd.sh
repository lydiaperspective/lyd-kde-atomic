#!/usr/bin/env bash
set -Eeuo pipefail

# Enable boot-time user lingering and the standard /var/lydsrv layout.
test -f /etc/systemd/system/lyd-enable-user-linger.path
test -f /etc/systemd/system/lyd-setup-server-storage.service
chmod 0755 /usr/libexec/lyd/setup-server-storage
install -d /etc/systemd/system/multi-user.target.wants
ln -sfn /etc/systemd/system/lyd-enable-user-linger.service /etc/systemd/system/multi-user.target.wants/lyd-enable-user-linger.service
ln -sfn /etc/systemd/system/lyd-enable-user-linger.path /etc/systemd/system/multi-user.target.wants/lyd-enable-user-linger.path
ln -sfn /etc/systemd/system/lyd-setup-server-storage.service /etc/systemd/system/multi-user.target.wants/lyd-setup-server-storage.service

# Use Lyd's weekly update runner, which stages bootc updates and reloads
# systemd without rebooting the machine automatically.
systemctl disable bootc-fetch-apply-updates.timer 2>/dev/null || true
systemctl enable lydmanage-updates.timer
systemctl enable lyd-systemd-daemon-reload.service

echo "Lyd server additions configured."
