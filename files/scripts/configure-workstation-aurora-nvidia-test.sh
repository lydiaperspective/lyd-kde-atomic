#!/usr/bin/env bash
set -Eeuo pipefail

# Aurora is the upstream base for this experiment. The GTX 10-series needs
# RPM Fusion's proprietary 580xx driver; Aurora's NVIDIA-open image is not
# compatible with Pascal GPUs.
rpm -q xorg-x11-drv-nvidia-580xx >/dev/null 2>&1 || {
  echo "RPM Fusion's proprietary NVIDIA 580xx userspace package is missing." >&2
  exit 1
}
command -v nvidia-smi >/dev/null 2>&1 || {
  echo "nvidia-smi is missing from the NVIDIA 580xx driver stack." >&2
  exit 1
}

# Fedora 42+ Composefs roots cannot be remounted by systemd-remount-fs.
install -d /etc/systemd/system
ln -sfn /dev/null /etc/systemd/system/systemd-remount-fs.service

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
Lyd Atomic Aurora Base Test
Aurora KDE base with RPM Fusion proprietary NVIDIA 580xx driver
Experimental comparison image with Lyd workstation tools and Mystical theme
Waterfox is provided as a Flathub Flatpak and is the default browser.
This image is experimental and is not part of the standard Lyd Atomic release set.
EOF
