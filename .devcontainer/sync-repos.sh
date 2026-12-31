#!/usr/bin/env bash
# Clone sibling repos once and keep them fast-forwarded on later updates.
# Do not rm -rf existing checkouts; that destroys uncommitted Codespace work.
set -uo pipefail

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
    if ! git clone "$url" "$target" 2>/dev/null; then
      echo "Warning: failed to clone $relpath" >&2
      continue
    fi
    continue
  fi

  # A freshly cloned or reset checkout may not have HEAD resolved yet.
  if ! git -C "$target" rev-parse --verify --quiet HEAD >/dev/null 2>&1; then
    echo "Skipping $relpath (HEAD not resolved)"
    continue
  fi

  if [ -n "$(git -C "$target" status --porcelain 2>/dev/null)" ]; then
    echo "Discarding uncommitted changes in $relpath"
    git -C "$target" reset --hard HEAD 2>/dev/null || true
    git -C "$target" clean -fd 2>/dev/null || true
  fi

  echo "Syncing $relpath"
  git -C "$target" fetch origin 2>/dev/null || true
  git -C "$target" pull --ff-only 2>/dev/null || echo "Skipping fast-forward for $relpath (branch diverged)"
done

echo "Sibling repos synced"
