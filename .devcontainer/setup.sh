#!/usr/bin/env bash
set -euo pipefail

# 1. Store Git credentials for all orgs
git config --global credential.helper store
echo "https://AlfredoBall:${MULTI_ORG_TOKEN}@github.com" > ~/.git-credentials

# 2. Decode private NuGet containers config
mkdir -p /home/vscode/.nuget
echo "$NUGET_CONTAINERS_CONFIG_BASE64" | base64 -d > /home/vscode/.nuget/nuget.containers.config

# 3. Mirror the reseller/ directory structure so relative paths resolve.
#    Codespace repo (workbench) is already at /workspaces/reseller-workbench.
#    We clone the sibling repos from amiasea-enterprise-reseller under /workspaces/reseller/.
mkdir -p /workspaces/reseller/capabilities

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
  target="/workspaces/reseller/$relpath"
  rm -rf "$target"
  mkdir -p "$(dirname "$target")"
  git clone "$url" "$target"
done
