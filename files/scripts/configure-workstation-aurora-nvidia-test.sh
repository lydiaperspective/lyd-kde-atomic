#!/usr/bin/env bash
set -Eeuo pipefail

# The BlueBuild akmods module supplies the proprietary NVIDIA 580 LTS
# userspace packages and a kernel-matched prebuilt module for Aurora's
# CoreOS-stable kernel stream.
rpm -q nvidia-driver >/dev/null 2>&1 || {
  echo "The proprietary NVIDIA driver package is missing." >&2
  exit 1
}
command -v nvidia-smi >/dev/null 2>&1 || {
  echo "nvidia-smi is missing from the NVIDIA driver stack." >&2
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
Aurora KDE base with Universal Blue's proprietary NVIDIA 580 LTS driver
Experimental comparison image with Lyd workstation tools and Mystical theme
Waterfox is provided as a Flathub Flatpak and is the default browser.
This image is experimental and is not part of the standard Lyd Atomic release set.
EOF
