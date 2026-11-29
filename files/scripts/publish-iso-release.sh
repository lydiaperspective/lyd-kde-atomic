#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 <edition> <image-tag> <output-directory>" >&2
  exit 2
fi

edition="$1"
image_tag="$2"
output_dir="$3"

command -v gh >/dev/null || { echo "GitHub CLI (gh) is required" >&2; exit 1; }
[[ -n "${GH_TOKEN:-}" ]] || { echo "GH_TOKEN is not set" >&2; exit 1; }
[[ -n "${GITHUB_REPOSITORY:-}" ]] || { echo "GITHUB_REPOSITORY is not set" >&2; exit 1; }
gh auth status --hostname github.com

mapfile -d '' iso_files < <(find "$output_dir" -maxdepth 1 -type f -name '*.iso' -print0)
if [[ ${#iso_files[@]} -ne 1 ]]; then
  echo "Expected exactly one ISO in $output_dir; found ${#iso_files[@]}" >&2
  exit 1
fi

iso="${iso_files[0]}"
iso_dir="$(dirname "$iso")"
iso_name="$(basename "$iso")"
checksum="$iso.sha256"
(
  cd "$iso_dir"
  sha256sum "$iso_name" > "$iso_name.sha256"
)

assets=()
size_bytes="$(stat -c '%s' "$iso")"
split_limit=$((1900 * 1000 * 1000))

if (( size_bytes > split_limit )); then
  echo "ISO exceeds the safe release-asset size; splitting into 1.9 GB parts."
  split --bytes=1900M --numeric-suffixes=1 --suffix-length=3 "$iso" "$iso.part-"
  shopt -s nullglob
  parts=( "$iso".part-* )
  shopt -u nullglob
  if (( ${#parts[@]} < 2 )); then
    echo "Expected multiple split parts, but split did not produce them." >&2
    exit 1
  fi
  assets+=( "${parts[@]}" )
  rm -f "$iso"
  cat > "$iso_dir/recombine-iso.sh" <<'RECOMBINE'
#!/usr/bin/env bash
set -Eeuo pipefail
DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
shopt -s nullglob
parts=( "$DIR"/lyd-atomic.iso.part-[0-9][0-9][0-9] )
shopt -u nullglob
(( ${#parts[@]} > 0 )) || { echo "No ISO parts found." >&2; exit 1; }
output="$DIR/lyd-atomic.iso"
[[ ! -e "$output" ]] || { echo "Refusing to overwrite $output" >&2; exit 1; }
cat "${parts[@]}" > "$output"
(cd "$DIR" && sha256sum -c lyd-atomic.iso.sha256)
echo "Reconstructed and verified: $output"
RECOMBINE
  chmod +x "$iso_dir/recombine-iso.sh"
  assets+=( "$checksum" "$iso_dir/recombine-iso.sh" )
else
  assets+=( "$iso" "$checksum" )
fi

safe_image_tag="$(printf '%s' "$image_tag" | tr -c 'A-Za-z0-9._-' '-')"
release_tag="iso-$edition-$safe_image_tag"
release_title="Lyd Atomic $edition ISO ($image_tag)"
release_notes="$(cat <<'NOTES'
Unified Lyd Atomic installer ISO. The installer downloads the selected edition during installation.

The ISO is named **lyd-atomic.iso**. SHA-256 checksum is included. If split into multiple assets, download every `lyd-atomic.iso.part-*` file and `recombine-iso.sh` into one directory, then run the script.
NOTES
)"

if gh release view "$release_tag" --repo "$GITHUB_REPOSITORY" >/dev/null 2>&1; then
  echo "Updating existing release $release_tag without deleting it."
  gh release upload "$release_tag" "${assets[@]}" --repo "$GITHUB_REPOSITORY" --clobber
  gh release edit "$release_tag" --repo "$GITHUB_REPOSITORY" --title "$release_title" --notes "$release_notes"
else
  echo "Creating release $release_tag with ${#assets[@]} assets."
  gh release create "$release_tag" "${assets[@]}" \
    --repo "$GITHUB_REPOSITORY" \
    --title "$release_title" \
    --notes "$release_notes" \
    --target "${GITHUB_SHA:-main}"
fi

echo "Published: https://github.com/$GITHUB_REPOSITORY/releases/tag/$release_tag"
