#!/usr/bin/env bash
set -Eeuo pipefail

enable_if_present() {
  local unit="$1"
  if systemctl cat "$unit" >/dev/null 2>&1; then
    systemctl enable "$unit"
  else
    echo "Steam Deck: optional unit not present, skipping: $unit"
  fi
}

enable_global_if_present() {
  local unit="$1"
  if [[ -f "/usr/lib/systemd/user/$unit" || -f "/etc/systemd/user/$unit" ]]; then
    systemctl --global enable "$unit"
  else
    echo "Steam Deck: optional user unit not present, skipping: $unit"
  fi
}

SESSION_FILE=/usr/share/wayland-sessions/gamescope-session-ogui-steam.desktop
if [[ ! -f "$SESSION_FILE" ]]; then
  echo "Missing Gamescope Steam session: $SESSION_FILE" >&2
  exit 1
fi

PLATFORM=/usr/share/steamos-manager/platform.toml
if [[ ! -f "$PLATFORM" ]]; then
  echo "Missing SteamOS Manager platform configuration: $PLATFORM" >&2
  exit 1
fi

python3 - "$PLATFORM" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
lines = path.read_text().splitlines()
out = []
in_session = False
session_seen = False
desktop_written = False

for line in lines:
    stripped = line.strip()
    if stripped == "[session]":
        if in_session and not desktop_written:
            out.append('desktop = "plasma.desktop"')
            desktop_written = True
        in_session = True
        session_seen = True
        desktop_written = False
        out.append(line)
        continue
    if stripped.startswith("[") and stripped.endswith("]"):
        if in_session and not desktop_written:
            out.append('desktop = "plasma.desktop"')
            desktop_written = True
        in_session = False
    if in_session and re.match(r"^\s*desktop\s*=", line):
        if not desktop_written:
            out.append('desktop = "plasma.desktop"')
            desktop_written = True
        continue
    out.append(line)

if in_session and not desktop_written:
    out.append('desktop = "plasma.desktop"')
if not session_seen:
    out.extend(["", "[session]", 'desktop = "plasma.desktop"'])

path.write_text("\n".join(out) + "\n")
PY

# The minimal Kinoite base may already point display-manager.service at
# Plasma Login. Steam Deck requires SDDM for its Gamescope session, so replace
# that existing alias rather than letting systemctl enable fail on the conflict.
if systemctl cat sddm.service >/dev/null 2>&1; then
  systemctl enable --force sddm.service
else
  echo "Steam Deck: required SDDM unit is missing" >&2
  exit 1
fi
enable_if_present tailscaled.service
enable_if_present bluetooth.service
enable_if_present fwupd.service
enable_if_present lyd-systemd-daemon-reload.service
enable_if_present lyd-steamdeck-autologin.service

# Steam Decks use Valve's native input stack.
systemctl mask powerstation.service inputplumber.service || true
enable_if_present jupiter-fan-control.service
enable_if_present vpower.service
enable_if_present jupiter-biosupdate.service
enable_if_present jupiter-controller-update.service

enable_global_if_present steamos-manager.service
enable_global_if_present steamos-manager-session-cleanup.service
enable_global_if_present steamos-manager-configure-cecd.service
enable_global_if_present steamos-powerbuttond.service

install -d /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: lyd-atomic-minimal (Fedora Kinoite 45)
Boot session: Steam Gaming Mode (Gamescope)
Desktop session: KDE Plasma (selected through SteamOS Manager)
Deck hardware: Valve fan, power-button, audio, controller and firmware support
Additional features: Decky Loader setup helper, Tailscale, Bluetooth and fwupd
Management: lydmanage, lydsetup, lydm, lydhelp and lyd-decky
EOF
