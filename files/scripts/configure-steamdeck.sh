#!/usr/bin/env bash
set -Eeuo pipefail

# Bazzite Deck remains responsible for Steam Gaming Mode, Gamescope,
# SDDM/autologin, controller routing, firmware, audio, fan and power services.

required_paths=(
  /usr/share/wayland-sessions/gamescope-session-ogui-steam.desktop
  /usr/bin/lydmanage
  /usr/bin/lydm
  /usr/bin/lydsetup
  /usr/bin/lydhelp
  /usr/bin/lydev
  /usr/bin/lyd-decky
  /usr/bin/gh
  /usr/bin/tailscale
  /usr/share/plasma/look-and-feel/org.lydark.mystical.desktop/metadata.json
)

for path in "${required_paths[@]}"; do
  if [[ ! -e "$path" ]]; then
    echo "Lyd Steam Deck: expected component is missing: $path" >&2
    exit 1
  fi
done

install -d -m 0755 /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: ghcr.io/ublue-os/bazzite-deck:stable
Gaming session: Bazzite Steam Gaming Mode (Gamescope)
Desktop session: KDE Plasma with Lyd Mystical theme
Hardware support: Bazzite Steam Deck hardware, controller, audio, fan, power and firmware stack
System tools: Lyd management commands, Git, GitHub CLI, Android platform tools, Tailscale
Development tools: Distrobox, Podman and podman-compose
Tailscale: installed; service remains disabled by default
Decky Loader: use 'ujust setup-decky install' or 'lyd-decky install'
EOF

systemctl enable lyd-systemd-daemon-reload.service

echo "Lyd Steam Deck additions configured on top of Bazzite Deck."
