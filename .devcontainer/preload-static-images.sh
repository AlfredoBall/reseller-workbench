#!/usr/bin/env bash
# Pull static, rarely-changing infrastructure images during the prebuild so
# they are already cached when a Codespace boots from the snapshot.
set -euo pipefail

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker not available; skipping static image preload" >&2
  exit 0
fi

STATIC_IMAGES_FILE=".devcontainer/static-images.txt"
PULL_TIMEOUT="${STATIC_PULL_TIMEOUT:-900}"

if [ ! -f "$STATIC_IMAGES_FILE" ]; then
  echo "Static images manifest not found: $STATIC_IMAGES_FILE" >&2
  exit 0
fi

while IFS= read -r img || [ -n "$img" ]; do
  # Skip blank lines and comments.
  [ -z "$img" ] || [[ "$img" =~ ^[[:space:]]*# ]] && continue
  img="${img#"${img%%[![:space:]]*}"}"
  img="${img%"${img##*[![:space:]]}"}"
  [ -z "$img" ] && continue

  echo "Preloading static image: $img"
  if ! timeout "$PULL_TIMEOUT" docker pull "$img" >/dev/null 2>&1; then
    echo "Failed to preload static image: $img" >&2
    exit 1
  fi
done < "$STATIC_IMAGES_FILE"

echo "Static images preloaded"
