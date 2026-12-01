#!/usr/bin/env bash
set -Eeuo pipefail

# Recreate the Steam Gaming Mode integration used by Bazzite's Kinoite Deck
# image while keeping Lyd's Fedora Kinoite base and additions layer.

session_root=/usr/share/gamescope-session-plus
steam_session="$session_root/sessions.d/steam"
ogui_session="$session_root/sessions.d/ogui-steam"
bootstrap="$session_root/bootstrap_steam.tar.zst"
desktop_dir=/usr/share/wayland-sessions

for required in \
  "$session_root/gamescope-session-plus" \
  "$steam_session" \
  "$ogui_session" \
  /usr/libexec/hwsupport/non-valve-handheld-hardware \
  /usr/share/steamos-manager/platform.toml; do
  if [[ ! -e "$required" ]]; then
    echo "Lyd Steam Deck: required Bazzite Gamescope component is missing: $required" >&2
    exit 1
  fi
done

chmod +x "$session_root/gamescope-session-plus"

# Use the packaged Gamescope Session Plus launcher and its OGUI Steam session.
# The old Lyd desktop entry launched gamescope and Steam directly, bypassing
# Steam bootstrap, session setup, SteamOS Manager and session-scoped services.
python3 - "$steam_session" "$ogui_session" <<'PY'
from pathlib import Path
import re
import sys

steam_path, ogui_path = map(Path, sys.argv[1:])

steam = steam_path.read_text()
for key, value in {
    "GAMESCOPE_SESSION_STEAM_BOOTSTRAP_ARCHIVE": '"/usr/share/gamescope-session-plus/bootstrap_steam.tar.zst"',
    "GAMESCOPE_SESSION_STEAM_BOOTSTRAP_DIR": '"${HOME}/.local/share"',
}.items():
    pattern = rf"^export {key}=.*$"
    replacement = f"export {key}={value}"
    steam, count = re.subn(pattern, replacement, steam, flags=re.MULTILINE)
    if count != 1:
        raise SystemExit(f"Expected exactly one {key} assignment in {steam_path}, found {count}")
steam_path.write_text(steam)

ogui = ogui_path.read_text()
old = 'CLIENTCMD="opengamepadui --overlay-mode'
new = '/usr/libexec/hwsupport/non-valve-handheld-hardware && CLIENTCMD="opengamepadui --accessibility disabled --overlay-mode --steam-input --steamos-manager --skip-update-pack'
if old in ogui:
    ogui = ogui.replace(old, new, 1)
elif new not in ogui:
    raise SystemExit(f"Unrecognized OGUI Steam client command in {ogui_path}; refusing to patch an unknown version")
ogui_path.write_text(ogui)
PY

# Ship the verified Steam Deck stable client bootstrap in the image. This is
# the same archive format and manifest flow used by Bazzite's Deck builds.
install -d -m 0755 "$session_root"
manifest="$(mktemp)"
trap 'rm -f "$manifest"' EXIT
curl --fail --location --silent --show-error --retry 5 --retry-all-errors \
  --output "$manifest" \
  https://client-update.steamstatic.com/steam_client_steamdeck_stable_steamrt64
chmod +x /usr/libexec/lyd-steam-bootstrap
/usr/libexec/lyd-steam-bootstrap "$manifest" "$bootstrap"
setfattr -n user.component -v steam-bootstrap "$bootstrap"
setfattr -n user.update-interval -v yearly "$bootstrap"
rm -f /usr/libexec/lyd-steam-bootstrap

# InputPlumber's debug logging is enabled by Bazzite for handheld support.
if [[ -f /usr/lib/systemd/system/inputplumber.service ]]; then
  sed -i 's/LOG_LEVEL=info/LOG_LEVEL=debug/g' /usr/lib/systemd/system/inputplumber.service
fi

# Configure the platform metadata for the Kinoite/Plasma desktop session.
python3 - /usr/share/steamos-manager/platform.toml <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
text = path.read_text()
text = text.replace("/usr/lib/", "/usr/libexec/")
for section, values in {
    "session": {"desktop": '"plasma.desktop"'},
    "scx": {"scx_service": '"scx_loader.service"'},
}.items():
    match = re.search(rf"(?ms)^\[{re.escape(section)}\]\s*\n(.*?)(?=^\[|\Z)", text)
    if match:
        body = match.group(1)
        for key, value in values.items():
            assignment = rf"(?m)^{re.escape(key)}\s*=.*$"
            if re.search(assignment, body):
                body = re.sub(assignment, f"{key} = {value}", body)
            else:
                body = body.rstrip() + f"\n{key} = {value}\n"
        text = text[:match.start(1)] + body + text[match.end(1):]
    else:
        text = text.rstrip() + f"\n\n[{section}]\n"
        text += "".join(f"{key} = {value}\n" for key, value in values.items())
path.write_text(text)
PY

# Match Bazzite's Return to Gaming Mode shortcut where the Kinoite preset exists.
if [[ -f /etc/skel/Desktop/Return.desktop ]]; then
  sed -i 's|^Exec=.*|Exec=/usr/bin/return-to-gamemode|' /etc/skel/Desktop/Return.desktop
fi

# Attach the power button daemon to the OGUI Gamescope session, not every
# unrelated Plasma session.
powerbutton_unit=/usr/lib/systemd/user/steamos-powerbuttond.service
if [[ -f "$powerbutton_unit" ]]; then
  wants="/usr/lib/systemd/user/gamescope-session-plus@ogui-steam.service.wants"
  install -d -m 0755 "$wants"
  ln -sfn "$powerbutton_unit" "$wants/steamos-powerbuttond.service"
fi

# Move Steam's skeleton autostart entry to the system-wide location, as
# Bazzite does, so Steam Desktop Mode also starts the native client.
if [[ -f /etc/skel/.config/autostart/steam.desktop ]]; then
  install -d -m 0755 /etc/xdg/autostart
  mv /etc/skel/.config/autostart/steam.desktop /etc/xdg/autostart/steam.desktop
fi

# Enable SteamOS Manager and InputPlumber integration. Skip optional units
# absent from this Fedora/Kinoite package set.
for unit in steamos-manager.service inputplumber.service lyd-steamdeck-autologin.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl enable "$unit"
  fi
done

for unit in steamos-manager.service steamos-manager-session-cleanup.service steamos-manager-configure-cecd.service steamos-powerbuttond.service; do
  if [[ -f "/usr/lib/systemd/user/$unit" || -f "/etc/systemd/user/$unit" ]]; then
    systemctl --global enable "$unit"
  fi
done

if [[ -f /usr/lib/systemd/user/gamemode-news-hook.service ]]; then
  sed -i 's/@steam/@ogui-steam/g' /usr/lib/systemd/user/gamemode-news-hook.service
  sed -i '/^\[Service\]$/a KillSignal=SIGKILL\nSuccessExitStatus=SIGKILL\nTimeoutStopSec=2s\nTimeoutStopFailureMode=kill' /usr/lib/systemd/user/gamemode-news-hook.service
  systemctl --global enable gamemode-news-hook.service
fi

# Keep standalone daemons disabled where SteamOS Manager owns the hardware
# integration. This avoids competing fan/power management services.
for unit in powerstation.service vpower.service jupiter-fan-control.service acpid.service input-remapper.service jupiter-biosupdate.service jupiter-controller-update.service; do
  if [[ -f "/usr/lib/systemd/system/$unit" || -f "/etc/systemd/system/$unit" ]]; then
    systemctl disable "$unit" || true
  fi
done
if [[ -f /usr/lib/systemd/system/uupd.timer || -f /etc/systemd/system/uupd.timer ]]; then
  systemctl disable uupd.timer || true
fi
if [[ -f /usr/lib/systemd/user/sdgyrodsu.service || -f /etc/systemd/user/sdgyrodsu.service ]]; then
  systemctl --global disable sdgyrodsu.service || true
fi

# Prefer Bazzite's OGUI Steam session for automatic login. The package
# also installs a conventional Steam session, so do not let filesystem order
# decide which one SDDM starts.
python3 - <<'PY'
from pathlib import Path

path = Path("/usr/libexec/lyd-steamdeck-autologin")
if path.exists():
    text = path.read_text()
    old = 'session_file="$(find /usr/share/wayland-sessions -maxdepth 1 -type f -iname \'*gamescope*steam*.desktop\' -print -quit 2>/dev/null || true)"'
    new = 'session_file="$(find /usr/share/wayland-sessions -maxdepth 1 -type f -iname \'*ogui*steam*.desktop\' -print -quit 2>/dev/null || true)"'
    if old in text:
        text = text.replace(old, new, 1)
    elif new not in text:
        raise SystemExit(f"Could not find the expected Gamescope session selection in {path}")
    path.write_text(text)
PY

# Remove the legacy direct-launch entry. The session supplied by
# gamescope-session-ogui-steam must be the one SDDM presents.
rm -f "$desktop_dir/lyd-gamescope.desktop"
mapfile -t session_entries < <(grep -l 'gamescope-session-plus' "$desktop_dir"/*.desktop 2>/dev/null || true)
if (( ${#session_entries[@]} == 0 )); then
  echo "Lyd Steam Deck: no packaged Gamescope Session Plus desktop entry was found." >&2
  find "$desktop_dir" -maxdepth 1 -type f -name '*.desktop' -printf '%f\n' 2>/dev/null | sort >&2 || true
  exit 1
fi

echo "Lyd Steam Deck: Bazzite-style Gamescope Session Plus, OGUI Steam, bootstrap and SteamOS Manager integration configured."
