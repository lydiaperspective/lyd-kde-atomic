#!/usr/bin/env bash
set -Eeuo pipefail

# Bazzite Deck owns the Gamescope session, SDDM behavior, SteamOS Manager,
# controller routing, Deck hardware services, firmware and power management.
# Do not reconfigure or disable those upstream components here.

required_paths=(
  /usr/share/wayland-sessions/gamescope-session-ogui-steam.desktop
  /usr/bin/lydmanage
  /usr/bin/lydsetup
  /usr/bin/lyd-decky
)

for path in "${required_paths[@]}"; do
  if [[ ! -e "$path" ]]; then
    echo "Lyd Steam Deck: expected Bazzite/Lyd component is missing: $path" >&2
    exit 1
  fi
done

install -d -m 0755 /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: ghcr.io/ublue-os/bazzite-deck:stable
Gaming session: Bazzite Steam Gaming Mode (Gamescope)
Desktop session: KDE Plasma (Bazzite)
Hardware support: Bazzite Steam Deck hardware, controller, audio, fan, power and firmware stack
Networking: Bazzite Tailscale integration (disabled by default)
Lyd additions: Lyd management tools, version banner, image information and Decky helper
Decky Loader: use 'ujust setup-decky install' or 'lyd-decky install'
EOF

systemctl enable lyd-systemd-daemon-reload.service

echo "Lyd Steam Deck integration configured on top of Bazzite Deck."
