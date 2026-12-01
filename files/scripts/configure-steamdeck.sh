#!/usr/bin/env bash
set -Eeuo pipefail

# Steam Deck hardware and Gamescope session packages are provided by the
# Steam Deck feature layer. Keep Plasma available as the alternate desktop.
session_file="$(find /usr/share/wayland-sessions -maxdepth 1 -type f -iname '*gamescope*steam*.desktop' -print -quit 2>/dev/null || true)"
if [[ -z "$session_file" ]]; then
  session_file="$(find /usr/share/wayland-sessions -maxdepth 1 -type f -iname '*gamescope*.desktop' -print -quit 2>/dev/null || true)"
fi
if [[ -z "$session_file" ]]; then
  echo "Lyd Steam Deck: no Gamescope session desktop file was installed." >&2
  echo "Available Wayland sessions:" >&2
  find /usr/share/wayland-sessions -maxdepth 1 -type f -name '*.desktop' -printf '%f\\n' 2>/dev/null | sort >&2 || true
  exit 1
fi

required_paths=(/usr/bin/steam /usr/bin/gamescope /usr/bin/lyd-decky)
for path in "${required_paths[@]}"; do
  if [[ ! -e "$path" ]]; then
    echo "Lyd Steam Deck: expected component is missing: $path" >&2
    exit 1
  fi
done

for unit in bluetooth.service inputplumber.service jupiter-fan-control.service steam-powerbuttond.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl enable "$unit"
  fi
done
systemctl enable lyd-steamdeck-autologin.service

install -d -m 0755 /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: Fedora Kinoite / Lyd Atomic Workstation Base
Gaming session: Steam Gaming Mode through Gamescope Session
Desktop session: KDE Plasma (alternate session)
Hardware support: Steam Deck controller, fan, power, audio and firmware components
System tools: Lyd management commands, Git, GitHub CLI, Android platform tools and Tailscale
Decky Loader: use 'lyd-decky' to manage installation
EOF

echo "Lyd Steam Deck hardware and Gamescope session configured."
