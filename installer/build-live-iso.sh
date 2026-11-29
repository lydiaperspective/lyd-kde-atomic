#!/usr/bin/env bash
set -Eeuo pipefail

output_dir="${1:-output}"
mkdir -p "$output_dir"

sudo podman build --pull=always \
  --file installer/Containerfile \
  --tag localhost/lyd-kde-live:latest .

sudo podman run --rm --privileged \
  --security-opt label=disable \
  -v "$PWD/$output_dir:/output" \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  ghcr.io/osbuild/image-builder-cli:latest \
  build \
  --bootc-ref localhost/lyd-kde-live:latest \
  --bootc-default-fs btrfs \
  --output-dir /output \
  bootc-generic-iso

mapfile -t iso_files < <(find "$output_dir" -maxdepth 1 -type f -name '*.iso' -print)
if [[ ${#iso_files[@]} -ne 1 ]]; then
  echo "Expected exactly one ISO, found ${#iso_files[@]}" >&2
  exit 1
fi

mv "${iso_files[0]}" "$output_dir/lyd-kde-live.iso"
test -s "$output_dir/lyd-kde-live.iso"
