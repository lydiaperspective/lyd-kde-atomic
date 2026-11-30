#!/usr/bin/env bash
set -Eeuo pipefail

# A server should never start a graphical session.
install -d /etc/systemd/system
ln -sfn /usr/lib/systemd/system/multi-user.target /etc/systemd/system/default.target
ln -sfn /dev/null /etc/systemd/system/systemd-remount-fs.service

# Cockpit is socket-activated and exposed only through firewalld's cockpit service.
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

# Keep rootless Podman containers configured for restart available at boot.
if [[ -f /usr/lib/systemd/user/podman-restart.service ]]; then
  systemctl --global enable podman-restart.service
fi

# Disable sleep on an always-on headless server.
install -d /etc/systemd/sleep.conf.d
cat > /etc/systemd/sleep.conf.d/10-disable-sleep.conf <<'SLEEP'
[Sleep]
AllowSuspend=no
AllowHibernation=no
AllowSuspendThenHibernate=no
AllowHybridSleep=no
SLEEP

echo "Lyd Server Base configured: headless target, Cockpit, firewalld and rootless Podman support."
