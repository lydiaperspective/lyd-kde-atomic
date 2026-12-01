#!/usr/bin/env bash
set -Eeuo pipefail

# Fedora 42+ Composefs roots cannot be remounted by systemd-remount-fs.
# Root mount options from /etc/fstab are not applied to the live Composefs
# overlay; attempting the remount fails with:
#   overlay: No changes allowed in reconfiguration
# Fedora's Atomic Desktops workaround is to mask this service and manage any
# required root mount options through kernel arguments. These images do not
# define custom /proc, /sys, or /dev entries in /etc/fstab.
install -d /etc/systemd/system
ln -sfn /dev/null /etc/systemd/system/systemd-remount-fs.service

# Sleep is intentionally disabled only for the headless server edition.
install -d /etc/systemd/sleep.conf.d
cat > /etc/systemd/sleep.conf.d/10-disable-sleep.conf <<'SLEEP'
[Sleep]
AllowSuspend=no
AllowHibernation=no
AllowSuspendThenHibernate=no
AllowHybridSleep=no
SLEEP


# Keep the server image headless even if the base image's default target changes.
mkdir -p /etc/systemd/system
ln -sfn /usr/lib/systemd/system/multi-user.target /etc/systemd/system/default.target

# Fail the image build if the Cockpit web service was not actually installed.
for package in cockpit cockpit-ws cockpit-system cockpit-podman; do
  rpm -q "$package" >/dev/null || {
    echo "Required Cockpit package is missing from the server image: $package" >&2
    exit 1
  }
done

# Cockpit is socket-activated; cockpit.service is expected to start on demand.
test -f /usr/lib/systemd/system/cockpit.socket || {
  echo "cockpit.socket unit is missing from the server image." >&2
  exit 1
}
mkdir -p /etc/systemd/system/sockets.target.wants
ln -sfn /usr/lib/systemd/system/cockpit.socket /etc/systemd/system/sockets.target.wants/cockpit.socket

# Prepare the local CA directory used by swtpm for Cockpit virtual machines.
# The directory must be writable by the tss account and carry the SELinux
# context defined by the installed swtpm policy.
if ! getent passwd tss >/dev/null || ! getent group tss >/dev/null; then
  echo "The swtpm tss user/group is missing from the server image." >&2
  exit 1
fi
install -d -o tss -g tss -m 0750 /var/lib/swtpm-localca
if command -v restorecon >/dev/null 2>&1; then
  restorecon -RFv /var/lib/swtpm-localca
else
  echo "restorecon is required to label /var/lib/swtpm-localca correctly." >&2
  exit 1
fi

# Open Cockpit's standard HTTPS management port in firewalld's default zone.
if command -v firewall-offline-cmd >/dev/null 2>&1; then
  firewall-offline-cmd --add-service=cockpit
else
  echo "firewall-offline-cmd is missing; cannot configure the Cockpit firewall rule." >&2
  exit 1
fi

# Enable Podman's rootless restart helper for every user systemd manager.
# Containers must be created as the intended admin user with --restart=always
# or --restart=unless-stopped. Linger keeps that user's manager alive at boot
# and after logout.
user_restart_unit="/usr/lib/systemd/user/podman-restart.service"
if [[ ! -f "$user_restart_unit" ]]; then
  echo "Podman's rootless podman-restart.service is missing." >&2
  exit 1
fi
systemctl --global enable podman-restart.service

# Enable a boot-time account scan and a path watcher so accounts created later
# (for example by first-boot setup) also receive lingering.
test -f /etc/systemd/system/lyd-enable-user-linger.path || {
  echo "The Lyd user-linger path unit is missing." >&2
  exit 1
}
mkdir -p /etc/systemd/system/multi-user.target.wants
ln -sfn /etc/systemd/system/lyd-enable-user-linger.service /etc/systemd/system/multi-user.target.wants/lyd-enable-user-linger.service
mkdir -p /etc/systemd/system
ln -sfn /etc/systemd/system/lyd-enable-user-linger.path /etc/systemd/system/multi-user.target.wants/lyd-enable-user-linger.path

# Initialize the standardized /var/lydsrv tree for the install-time wheel administrator.
test -f /usr/libexec/lyd/setup-server-storage || {
  echo "The Lyd server storage setup helper is missing." >&2
  exit 1
}
test -f /etc/systemd/system/lyd-setup-server-storage.service || {
  echo "The Lyd server storage setup service is missing." >&2
  exit 1
}
chmod 0755 /usr/libexec/lyd/setup-server-storage
ln -sfn /etc/systemd/system/lyd-setup-server-storage.service /etc/systemd/system/multi-user.target.wants/lyd-setup-server-storage.service

# Keep the server on the Lyd Atomic weekly update schedule rather than the
# generic bootc timer. The shared runner updates system Flatpaks, stages bootc,
# reloads systemd after staging, and checks firmware; it does not reboot.
systemctl disable bootc-fetch-apply-updates.timer 2>/dev/null || true
systemctl enable lydmanage-updates.timer
systemctl enable lyd-systemd-daemon-reload.service


echo "Server image configured: headless target, sleep disabled, Cockpit socket, rootless Podman restart, persistent user lingering, and standardized /var/lydsrv storage."
