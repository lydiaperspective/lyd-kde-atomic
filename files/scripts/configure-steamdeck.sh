#!/usr/bin/env bash
set -Eeuo pipefail

# Bazzite Deck owns display-manager, autologin, Gamescope, SteamOS Manager,
# input, power, fan and firmware service configuration. Do not override those
# services here; this script only validates the upstream Deck session and adds
# Lyd image metadata.

SESSION_FILE=/usr/share/wayland-sessions/gamescope-session-ogui-steam.desktop
if [[ ! -f "$SESSION_FILE" ]]; then
  echo "Missing Bazzite Gamescope Steam session: $SESSION_FILE" >&2
  exit 1
fi

PLATFORM=/usr/share/steamos-manager/platform.toml
if [[ ! -f "$PLATFORM" ]]; then
  echo "Missing Bazzite SteamOS Manager platform configuration: $PLATFORM" >&2
  exit 1
fi

if ! grep -Eq '^desktop[[:space:]]*=[[:space:]]*"plasma\.desktop"' "$PLATFORM"; then
  echo "Bazzite Deck platform configuration does not select the Plasma desktop." >&2
  exit 1
fi

install -d /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: Bazzite Deck (stable)
Boot session: Bazzite Steam Gaming Mode (Gamescope)
Desktop session: Bazzite KDE Plasma Desktop Mode
Hardware, input, power, fan, firmware, Bluetooth, Wi-Fi and SD-card support: maintained by Bazzite
Lyd additions: branding, management tools, optional Tailscale and Decky setup helper
EOF
