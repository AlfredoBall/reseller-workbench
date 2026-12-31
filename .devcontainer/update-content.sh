#!/usr/bin/env bash
# Refresh checked-out content during prebuild/incremental updates.
# NuGet restore is intentionally not here: the private feed credentials are only
# available in live Codespace sessions (setup.sh/postStartCommand), not in the
# prebuild runner's non-user context.
set -euo pipefail

bash .devcontainer/sync-repos.sh || true

echo "Content updated"
