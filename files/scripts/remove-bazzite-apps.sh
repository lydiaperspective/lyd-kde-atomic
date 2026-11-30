#!/usr/bin/env bash
set -Eeuo pipefail

# Remove desktop utilities inherited from Bazzite that Lyd does not ship.
# Resolve package ownership from installed files where names vary by release,
# then remove known RPMs only when present.
packages=(
  htop
  input-remapper
  rom-properties
  rom-properties-kf6
  virt-viewer
  gnome-disk-utility
  lutris
  bazzite-portal
)
installed=()
for package in "${packages[@]}"; do
  if rpm -q "$package" >/dev/null 2>&1; then
    installed+=("$package")
  fi
done
if (("${#installed[@]}")); then
  dnf5 remove -y --noautoremove "${installed[@]}"
fi

# Bazaar is a system Flatpak on Bazzite. Discover is installed by the Lyd
# workstation layer and remains the graphical software centre.
if command -v flatpak >/dev/null 2>&1; then
  flatpak uninstall --system --noninteractive --assumeyes io.github.kolunmi.Bazaar >/dev/null 2>&1 || true
  flatpak uninstall --system --noninteractive --assumeyes net.lutris.Lutris >/dev/null 2>&1 || true
fi

# Remove Bazzite-branded launchers and their support files.
rm -f \
  /usr/share/applications/bbrew.desktop \
  /usr/share/applications/bazzite-documentation.desktop \
  /etc/skel/.config/autostart/bazzite-portal.desktop \
  /usr/share/applications/yafti-gtk.desktop \
  /usr/share/applications/yafti.desktop \
  /usr/bin/bbrew-helper \
  /etc/profile.d/verify_motd.sh
rm -rf /usr/share/ublue-os/docs /usr/share/ublue-os/motd

# Remove shell startup hooks that invoke the Bazzite/Universal Blue MOTD.
for directory in /etc/profile.d /etc/bashrc.d /etc/fish/conf.d /usr/share/fish/vendor_conf.d; do
  [[ -d "$directory" ]] || continue
  while IFS= read -r -d '' file; do
    if grep -IqE 'ublue-motd|MOTD_TEMPLATE_FILE|/usr/share/ublue-os/motd' "$file"; then
      rm -f "$file"
    fi
  done < <(find "$directory" -type f -print0)
done

# Delete the Bazzite Portal configuration if its RPM remains for shared
# command-line utilities; no Portal UI or documentation app is exposed.
rm -f /usr/share/applications/*yafti*.desktop
rm -rf /usr/share/yafti
