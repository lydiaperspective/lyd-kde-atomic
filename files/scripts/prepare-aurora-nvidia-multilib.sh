#!/usr/bin/env bash
set -Eeuo pipefail

# Aurora's x86_64 Mesa packages use an epoch that may not match Fedora's
# i686 builds. Universal Blue's NVIDIA installer expects these multilib
# packages to come from negativo17's multimedia repository.
if [[ "$(rpm -E '%{_arch}')" != "x86_64" ]]; then
  exit 0
fi

install -d /etc/yum.repos.d
curl -fLsS --retry 5 \
  https://negativo17.org/repos/fedora-multimedia.repo \
  -o /etc/yum.repos.d/negativo17-fedora-multimedia.repo

dnf5 makecache
dnf5 install -y \
  mesa-dri-drivers.i686 \
  mesa-filesystem.i686 \
  mesa-libEGL.i686 \
  mesa-libGL.i686 \
  mesa-libgbm.i686 \
  mesa-vulkan-drivers.i686
