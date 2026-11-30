#!/usr/bin/env bash
set -Eeuo pipefail

# Lyd exposes Discover as a Flatpak-only software store. Do not allow its
# default backend selection to surface host RPM/rpm-ostree packages.
discover_desktop=/usr/share/applications/org.kde.discover.desktop
if [[ -f "$discover_desktop" ]]; then
  sed -i -E '/^Exec=plasma-discover([[:space:]]|$)/ {
    /^Exec=plasma-discover --backends flatpak([[:space:]]|$)/! s|^Exec=plasma-discover|Exec=plasma-discover --backends flatpak|
  }' "$discover_desktop"
fi

# PackageKit is intentionally unused; prevent service/socket activation and
# offline-update hooks from producing failed-unit messages during startup.
install -d /etc/systemd/system
for unit in packagekit.service packagekit.socket packagekit-offline-update.service; do
  ln -sfn /dev/null "/etc/systemd/system/$unit"
done
