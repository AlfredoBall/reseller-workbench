#!/usr/bin/env bash
# Pull moving/:latest images on every Codespace start/resume. A docker pull on
# an unchanged image is a quick layer check; when a tag moved, only changed
# layers are downloaded. Failures are warnings so a registry hiccup does not
# block workspace startup.
set -uo pipefail

MOVING_IMAGES_FILE=".devcontainer/moving-images.txt"
PULL_TIMEOUT="${MOVING_PULL_TIMEOUT:-300}"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker not available; skipping moving image pulls" >&2
  exit 0
fi

if [ ! -f "$MOVING_IMAGES_FILE" ]; then
  echo "Moving images manifest not found: $MOVING_IMAGES_FILE" >&2
  exit 0
fi

# ghcr.io images may be private; a live Codespace uses the user's scoped token.
if [ -n "${GITHUB_TOKEN:-}" ]; then
  echo "${GITHUB_TOKEN}" | docker login ghcr.io -u "${GITHUB_ACTOR:-x-access-token}" --password-stdin >/dev/null 2>&1 || true
fi

while IFS= read -r img || [ -n "$img" ]; do
  [ -z "$img" ] || [[ "$img" =~ ^[[:space:]]*# ]] && continue
  img="${img#"${img%%[![:space:]]*}"}"
  img="${img%"${img##*[![:space:]]}"}"
  [ -z "$img" ] && continue

  echo "Checking for updates: $img"
  if timeout "$PULL_TIMEOUT" docker pull "$img" >/dev/null 2>&1; then
    echo "  ready: $img"
  else
    echo "  WARNING: failed to pull $img within ${PULL_TIMEOUT}s; using local cache if present" >&2
  fi
done < "$MOVING_IMAGES_FILE"

echo "Moving image checks complete"
