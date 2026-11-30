#!/usr/bin/env bash
set -Eeuo pipefail

# Fedora 42+ Composefs roots cannot be remounted by systemd-remount-fs.
install -d /etc/systemd/system
ln -sfn /dev/null /etc/systemd/system/systemd-remount-fs.service

# BlueBuild's proprietary NVIDIA base installs the signed 580.x driver stack.
rpm -q nvidia-driver >/dev/null 2>&1 || {
  echo "The proprietary NVIDIA driver package is missing." >&2
  exit 1
}
command -v nvidia-smi >/dev/null 2>&1 || {
  echo "nvidia-smi is missing from the proprietary NVIDIA feature image." >&2
  exit 1
}

systemctl enable lyd-swapfile.service

install -d /etc/xdg
cat > /etc/xdg/mimeapps.list <<'EOF'
[Default Applications]
x-scheme-handler/http=net.waterfox.waterfox.desktop
x-scheme-handler/https=net.waterfox.waterfox.desktop
text/html=net.waterfox.waterfox.desktop
application/xhtml+xml=net.waterfox.waterfox.desktop
EOF

install -d /usr/local/share/applications
for desktop_file in firefox.desktop org.mozilla.firefox.desktop org.mozilla.firefox-rpm.desktop; do
  cat > "/usr/local/share/applications/$desktop_file" <<'DESKTOP'
[Desktop Entry]
Hidden=true
DESKTOP
done

install -d /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic NVIDIA
Fedora Kinoite with BlueBuild's signed proprietary NVIDIA 580.x driver stack
KDE Plasma workstation with Lyd customizations
Waterfox is provided as a Flathub Flatpak and is the default browser.
System image switching and updates are managed with lydmanage; see lydhelp.
EOF
