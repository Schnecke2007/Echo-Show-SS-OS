#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BLUEPRINT="$ROOT_DIR/device/checkers/blueprint.toml"
OUTPUT_DIR="${OUTPUT_DIR:-$ROOT_DIR/dist}"

if ! command -v image-builder >/dev/null 2>&1; then
  echo "ERROR: image-builder is not installed." >&2
  exit 127
fi

if [[ ! -f "$BLUEPRINT" ]]; then
  echo "ERROR: missing blueprint: $BLUEPRINT" >&2
  exit 2
fi

mkdir -p "$OUTPUT_DIR"

echo "Checking Fedora 45 AArch64 image types..."
image-builder list --filter distro:fedora-45 --filter arch:aarch64

echo "Building Strontium Linux staging image for AArch64..."
if (( EUID == 0 )); then
  IMAGE_BUILDER=(image-builder)
else
  IMAGE_BUILDER=(sudo image-builder)
fi

"${IMAGE_BUILDER[@]}" build \
  --distro fedora-45 \
  --arch aarch64 \
  --blueprint "$BLUEPRINT" \
  --output-dir "$OUTPUT_DIR" \
  --with-manifest \
  --with-sbom \
  --with-buildlog \
  minimal-raw-xz

echo "Build command completed. Artifacts:"
find "$OUTPUT_DIR" -maxdepth 1 -type f -printf '%f (%s bytes)\n' | sort

echo "NOTICE: this is a generic staging image, NOT a flashable Echo Show image."
