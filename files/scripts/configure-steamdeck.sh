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

disable_if_present() {
  local unit="$1"
  if systemctl cat "$unit" >/dev/null 2>&1; then
    systemctl disable "$unit" || true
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

disable_global_if_present() {
  if [[ -f "/usr/lib/systemd/user/$1" || -f "/etc/systemd/user/$1" ]]; then
    systemctl --global disable "$1" || true
  fi
}

SESSION_FILE=/usr/share/wayland-sessions/gamescope-session-ogui-steam.desktop
if [[ ! -f "$SESSION_FILE" ]]; then
  echo "Missing Gamescope Steam session: $SESSION_FILE" >&2
  exit 1
fi

SESSION_DIR=/usr/share/gamescope-session-plus/sessions.d
SESSION_LAUNCHER=/usr/share/gamescope-session-plus/gamescope-session-plus
if [[ ! -f "$SESSION_LAUNCHER" ]]; then
  echo "Missing Gamescope Session Plus launcher: $SESSION_LAUNCHER" >&2
  exit 1
fi
chmod +x "$SESSION_LAUNCHER"
for session in steam ogui-steam; do
  if [[ ! -f "$SESSION_DIR/$session" ]]; then
    echo "Missing Gamescope session definition: $SESSION_DIR/$session" >&2
    exit 1
  fi
done

PLATFORM=/usr/share/steamos-manager/platform.toml
if [[ ! -f "$PLATFORM" ]]; then
  echo "Missing SteamOS Manager platform configuration: $PLATFORM" >&2
  exit 1
fi

# Bazzite adjusts SteamOS Manager's packaged helper paths for Fedora's
# /usr/libexec layout before selecting Plasma as the return desktop.
sed -i 's|/usr/lib/|/usr/libexec/|g' "$PLATFORM"

# Tell SteamOS Manager that returning from Gaming Mode should return to Plasma.
python3 - "$PLATFORM" <<'PY'
from pathlib import Path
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
        in_session = True
        session_seen = True
        desktop_written = False
        out.append(line)
        continue
    if stripped.startswith("[") and stripped.endswith("]"):
        if in_session and not desktop_written:
            out.append('desktop = "plasma.desktop"')
        in_session = False
    if in_session and stripped.startswith("desktop"):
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

# SDDM selects the Gamescope session on login; the custom one-shot service
# writes this configuration after the first real user account is created.
if systemctl cat sddm.service >/dev/null 2>&1; then
  systemctl enable sddm.service
else
  echo "Steam Deck: required SDDM unit is missing" >&2
  exit 1
fi

enable_if_present tailscaled.service
enable_if_present bluetooth.service
enable_if_present fwupd.service
enable_if_present lyd-systemd-daemon-reload.service
enable_if_present lyd-steamdeck-autologin.service

# Match Bazzite's SteamOS services: InputPlumber is required for controller
# routing; powerstation is not used by this Steam Deck configuration.
enable_if_present inputplumber.service
enable_if_present steamos-manager.service
disable_if_present powerstation.service

# SteamOS Manager's user services and power-button integration are installed
# globally so they start in the Gamescope user session.
enable_global_if_present steamos-manager.service
enable_global_if_present steamos-manager-session-cleanup.service
enable_global_if_present steamos-manager-configure-cecd.service
enable_global_if_present steamos-powerbuttond.service
disable_global_if_present sdgyrodsu.service

# Bazzite links the power-button daemon into the OpenGamepadUI Gamescope
# session's systemd user wants directory.
POWER_WANTS=/usr/lib/systemd/user/gamescope-session-plus@ogui-steam.service.wants
if [[ -f /usr/lib/systemd/user/steamos-powerbuttond.service ]]; then
  install -d "$POWER_WANTS"
  ln -sfn /usr/lib/systemd/user/steamos-powerbuttond.service \
    "$POWER_WANTS/steamos-powerbuttond.service"
fi

# Avoid competing hardware daemons; Bazzite ships these but leaves them off.
disable_if_present jupiter-fan-control.service
disable_if_present vpower.service
disable_if_present jupiter-biosupdate.service
disable_if_present jupiter-controller-update.service
disable_if_present acpid.service

install -d /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: lyd-atomic-minimal (Fedora Kinoite 45)
Boot session: Steam Gaming Mode (Gamescope / OpenGamepadUI Steam)
Desktop session: KDE Plasma (selected through SteamOS Manager)
Deck hardware: Valve controller, power-button, audio, gyro and firmware support
Additional features: Decky Loader setup helper, Tailscale, Bluetooth and fwupd
Management: lydmanage, lydsetup, lydm, lydhelp and lyd-decky
EOF
