#!/usr/bin/env bash
set -Eeuo pipefail

install -d /etc/xdg
cat > /etc/xdg/kdeglobals <<'EOF'
[General]
ColorScheme=BreezeDark

[KDE]
widgetStyle=Breeze

[Icons]
Theme=breeze-dark

[Cursor]
Theme=breeze_cursors
EOF

cat > /etc/xdg/ksplashrc <<'EOF'
[KSplash]
Theme=org.kde.breeze
EOF

systemctl enable lyd-systemd-daemon-reload.service

install -d /usr/share/lyd
cat > /usr/share/lyd/IMAGE-INFO <<'EOF'
Lyd Atomic Minimal KDE
Fedora Kinoite 45 base
Minimal KDE Plasma desktop with Breeze Dark defaults.
Flatpak and Discover are enabled; optional editions add their own applications and hardware support.
Lyd management tools: lydmanage, lydsetup, lydm and lydhelp.
EOF
