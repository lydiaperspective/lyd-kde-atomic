#!/usr/bin/env bash
set -Eeuo pipefail

# Bazzite builds its Steam Deck hardware and power-management RPMs in its
# dedicated COPR repository. Terra alone does not provide these packages.
dnf5 -y copr enable ublue-os/bazzite

# Match Bazzite's repository priority so these packages resolve consistently.
dnf5 -y config-manager setopt \
  "copr:copr.fedorainfracloud.org:ublue-os:bazzite.priority=98"
