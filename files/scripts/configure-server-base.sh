#!/usr/bin/env bash
set -Eeuo pipefail

# Fedora Atomic composefs roots cannot be remounted by systemd-remount-fs.
install -d /etc/systemd/system
ln -sfn /dev/null /etc/systemd/system/systemd-remount-fs.service

# Keep the server headless and disable suspend/hibernate.
ln -sfn /usr/lib/systemd/system/multi-user.target /etc/systemd/system/default.target
install -d /etc/systemd/sleep.conf.d
cat > /etc/systemd/sleep.conf.d/10-disable-sleep.conf <<'SLEEP'
[Sleep]
AllowSuspend=no
AllowHibernation=no
AllowSuspendThenHibernate=no
AllowHybridSleep=no
SLEEP

for package in cockpit cockpit-ws cockpit-system cockpit-podman; do
  rpm -q "$package" >/dev/null || {
    echo "Required Cockpit package is missing: $package" >&2
    exit 1
  }
done
test -f /usr/lib/systemd/system/cockpit.socket
install -d /etc/systemd/system/sockets.target.wants
ln -sfn /usr/lib/systemd/system/cockpit.socket /etc/systemd/system/sockets.target.wants/cockpit.socket

firewall-offline-cmd --add-service=cockpit

# Rootless containers should restart under each user's systemd manager.
test -f /usr/lib/systemd/user/podman-restart.service
systemctl --global enable podman-restart.service

echo "Fedora bootc server base configured: headless target, Cockpit and firewalld."
