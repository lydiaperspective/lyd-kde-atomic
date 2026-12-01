#!/usr/bin/env bash
set -Eeuo pipefail

# Ensure short power-button presses sleep instead of powering off.
logind_power_config=/etc/systemd/logind.conf.d/60-lyd-steamdeck-power.conf
plasma_power_config=/etc/xdg/powerdevilrc
if ! grep -q '^HandlePowerKey=suspend
# Steam Deck hardware, Gamescope and power management follow Bazzite's
# Kinoite Deck configuration. In particular, keep tuned-ppd from the
# Fedora Kinoite base and do not install power-profiles-daemon alongside it.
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
for command_name in steamosctl xdpyinfo dbus-run-session startplasma-wayland; do
  command -v "$command_name" >/dev/null 2>&1 || {
    echo "Lyd Steam Deck: required session component is missing: $command_name" >&2
    exit 1
  }
done
for path in "${required_paths[@]}"; do
  if [[ ! -e "$path" ]]; then
    echo "Lyd Steam Deck: expected component is missing: $path" >&2
    exit 1
  fi
done

# Bazzite enables the manager and InputPlumber for Steam Gaming Mode.
for unit in bluetooth.service inputplumber.service steamos-manager.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl enable "$unit"
  fi
done

# Bazzite enables these manager/power-button units for all user sessions.
for unit in steamos-manager.service steamos-manager-session-cleanup.service steamos-manager-configure-cecd.service steamos-powerbuttond.service; do
  if [[ -f "/usr/lib/systemd/user/$unit" || -f "/etc/systemd/user/$unit" ]]; then
    systemctl --global enable "$unit"
  fi
done

# Bazzite ships these components but leaves their standalone services off;
# SteamOS Manager owns the handheld power/fan integration.
for unit in powerstation.service vpower.service jupiter-fan-control.service acpid.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl disable "$unit" || true
  fi
done

systemctl enable lyd-steamdeck-autologin.service

install -d -m 0755 /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: Fedora Kinoite / Lyd Atomic Workstation Base
Gaming session: Steam Gaming Mode through Gamescope Session
Desktop session: KDE Plasma (alternate session)
Hardware support: Bazzite Deck hardware, InputPlumber, SteamOS Manager and Steam Deck audio
Power management: Tuned with SteamOS Manager and KDE TDP control applet
System tools: Lyd management commands, Git, GitHub CLI, Android platform tools and Tailscale
Decky Loader: use 'lyd-decky' to manage installation
EOF

echo "Lyd Steam Deck hardware, Bazzite-style power management and Gamescope session configured."
 "$logind_power_config"; then
  echo "Lyd Steam Deck: logind power-button action is not configured for suspend." >&2
  exit 1
fi
for profile in AC Battery LowBattery; do
  if ! grep -A2 "^\\[$profile\\]\\[SuspendAndShutdown\\]$" "$plasma_power_config" | grep -q '^PowerButtonAction=1
# Steam Deck hardware, Gamescope and power management follow Bazzite's
# Kinoite Deck configuration. In particular, keep tuned-ppd from the
# Fedora Kinoite base and do not install power-profiles-daemon alongside it.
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
for command_name in steamosctl xdpyinfo dbus-run-session startplasma-wayland; do
  command -v "$command_name" >/dev/null 2>&1 || {
    echo "Lyd Steam Deck: required session component is missing: $command_name" >&2
    exit 1
  }
done
for path in "${required_paths[@]}"; do
  if [[ ! -e "$path" ]]; then
    echo "Lyd Steam Deck: expected component is missing: $path" >&2
    exit 1
  fi
done

# Bazzite enables the manager and InputPlumber for Steam Gaming Mode.
for unit in bluetooth.service inputplumber.service steamos-manager.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl enable "$unit"
  fi
done

# Bazzite enables these manager/power-button units for all user sessions.
for unit in steamos-manager.service steamos-manager-session-cleanup.service steamos-manager-configure-cecd.service steamos-powerbuttond.service; do
  if [[ -f "/usr/lib/systemd/user/$unit" || -f "/etc/systemd/user/$unit" ]]; then
    systemctl --global enable "$unit"
  fi
done

# Bazzite ships these components but leaves their standalone services off;
# SteamOS Manager owns the handheld power/fan integration.
for unit in powerstation.service vpower.service jupiter-fan-control.service acpid.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl disable "$unit" || true
  fi
done

systemctl enable lyd-steamdeck-autologin.service

install -d -m 0755 /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: Fedora Kinoite / Lyd Atomic Workstation Base
Gaming session: Steam Gaming Mode through Gamescope Session
Desktop session: KDE Plasma (alternate session)
Hardware support: Bazzite Deck hardware, InputPlumber, SteamOS Manager and Steam Deck audio
Power management: Tuned with SteamOS Manager and KDE TDP control applet
System tools: Lyd management commands, Git, GitHub CLI, Android platform tools and Tailscale
Decky Loader: use 'lyd-decky' to manage installation
EOF

echo "Lyd Steam Deck hardware, Bazzite-style power management and Gamescope session configured."
; then
    echo "Lyd Steam Deck: Plasma power-button action is not configured for sleep in $profile profile." >&2
    exit 1
  fi
done

# Steam Deck hardware, Gamescope and power management follow Bazzite's
# Kinoite Deck configuration. In particular, keep tuned-ppd from the
# Fedora Kinoite base and do not install power-profiles-daemon alongside it.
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
for command_name in steamosctl xdpyinfo dbus-run-session startplasma-wayland; do
  command -v "$command_name" >/dev/null 2>&1 || {
    echo "Lyd Steam Deck: required session component is missing: $command_name" >&2
    exit 1
  }
done
for path in "${required_paths[@]}"; do
  if [[ ! -e "$path" ]]; then
    echo "Lyd Steam Deck: expected component is missing: $path" >&2
    exit 1
  fi
done

# Bazzite enables the manager and InputPlumber for Steam Gaming Mode.
for unit in bluetooth.service inputplumber.service steamos-manager.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl enable "$unit"
  fi
done

# Bazzite enables these manager/power-button units for all user sessions.
for unit in steamos-manager.service steamos-manager-session-cleanup.service steamos-manager-configure-cecd.service steamos-powerbuttond.service; do
  if [[ -f "/usr/lib/systemd/user/$unit" || -f "/etc/systemd/user/$unit" ]]; then
    systemctl --global enable "$unit"
  fi
done

# Bazzite ships these components but leaves their standalone services off;
# SteamOS Manager owns the handheld power/fan integration.
for unit in powerstation.service vpower.service jupiter-fan-control.service acpid.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl disable "$unit" || true
  fi
done

systemctl enable lyd-steamdeck-autologin.service

install -d -m 0755 /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Steam Deck
Base image: Fedora Kinoite / Lyd Atomic Workstation Base
Gaming session: Steam Gaming Mode through Gamescope Session
Desktop session: KDE Plasma (alternate session)
Hardware support: Bazzite Deck hardware, InputPlumber, SteamOS Manager and Steam Deck audio
Power management: Tuned with SteamOS Manager and KDE TDP control applet
System tools: Lyd management commands, Git, GitHub CLI, Android platform tools and Tailscale
Decky Loader: use 'lyd-decky' to manage installation
EOF

echo "Lyd Steam Deck hardware, Bazzite-style power management and Gamescope session configured."
