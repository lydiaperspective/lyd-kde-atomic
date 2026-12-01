#!/usr/bin/env bash
set -Eeuo pipefail

# Bazzite builds its Steam Deck hardware and power-management RPMs in its
# dedicated COPR repository. Terra alone does not provide these packages.
dnf5 -y copr enable ublue-os/bazzite

# steamdeck-dsp depends on the RNNoise LADSPA plugin. Fedora does not ship
# this plugin; the Audinux COPR provides the Fedora 45 package.
dnf5 -y copr enable ycollet/audinux

# Match Bazzite's repository priority so these packages resolve consistently.
dnf5 -y config-manager setopt \
  "copr:copr.fedorainfracloud.org:ublue-os:bazzite.priority=98"
