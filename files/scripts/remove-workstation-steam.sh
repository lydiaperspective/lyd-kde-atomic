#!/usr/bin/env bash
set -Eeuo pipefail
if rpm -q steam >/dev/null 2>&1; then
  dnf5 remove -y --noautoremove steam
fi
