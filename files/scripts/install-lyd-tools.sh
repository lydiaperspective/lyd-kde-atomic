#!/usr/bin/env bash
set -Eeuo pipefail

# These core Lyd commands are installed by every desktop feature image.
chmod 0755 /usr/bin/lydhelp /usr/bin/lydmanage /usr/bin/lydm /usr/bin/lydev /usr/bin/lydsetup

# Steam Deck helpers are only copied into Steam Deck additions images. This
# script is also reused by workstation/NVIDIA feature recipes, so make their
# executable permissions conditional instead of failing when they are absent.
for helper in \
  /usr/bin/lyd-steamdeck-session \
  /usr/bin/lyd-steamdeck-autologin-enable \
  /usr/bin/lyd-nested-desktop; do
  if [[ -f "$helper" ]]; then
    chmod 0755 "$helper"
  fi
done
