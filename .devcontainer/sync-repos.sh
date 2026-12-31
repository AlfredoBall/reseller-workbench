#!/usr/bin/env bash
# Clone sibling repos once and keep them fast-forwarded on later updates.
# Do not rm -rf existing checkouts; that destroys uncommitted Codespace work.
set -euo pipefail

RESELLER_ROOT="/workspaces/reseller"

repos=(
  "aspire-capability-architect|https://github.com/amiasea-enterprise-reseller/aspire-capability-architect.git"
  "capabilities/search-campaign|https://github.com/amiasea-enterprise-reseller/search-campaign.git"
  "capabilities/capability-achievement-exchange|https://github.com/amiasea-enterprise-reseller/capability-achievement-exchange.git"
  "capabilities/aquisition|https://github.com/amiasea-enterprise-reseller/aquisition.git"
  "capabilities/common|https://github.com/amiasea-enterprise-reseller/common.git"
  "dev-seeding|https://github.com/amiasea-enterprise-reseller/dev-seeding.git"
)

for entry in "${repos[@]}"; do
  relpath="${entry%%|*}"
  url="${entry##*|}"
  target="$RESELLER_ROOT/$relpath"

  mkdir -p "$(dirname "$target")"

  if [ ! -d "$target/.git" ]; then
    echo "Cloning $relpath"
    if ! git clone "$url" "$target"; then
      echo "Warning: failed to clone $relpath" >&2
      continue
    fi
  else
    if git -C "$target" diff-index --quiet HEAD --; then
      echo "Syncing $relpath"
      git -C "$target" fetch origin
      if ! git -C "$target" pull --ff-only; then
        echo "Skipping fast-forward for $relpath (branch diverged)"
      fi
    else
      echo "Skipping $relpath (uncommitted changes present)"
    fi
  fi
done

echo "Sibling repos synced"
