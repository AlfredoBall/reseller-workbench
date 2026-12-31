#!/usr/bin/env bash
set -euo pipefail

# Temporarily disabled while validating customizations.codespaces.repositories.
# Classic PAT in ~/.git-credentials overrides scoped tokens and is not available
# during GitHub Prebuilds (non-user context). Re-enable if sibling repo
# cloning/pulling fails under customizations.
# git config --global credential.helper store
# echo "https://AlfredoBall:${MULTI_ORG_TOKEN}@github.com" > ~/.git-credentials

# 2. Decode private NuGet containers config (live Codespace only).
mkdir -p /home/vscode/.nuget/NuGet
echo "$NUGET_CONTAINERS_CONFIG_BASE64" | base64 -d > /home/vscode/.nuget/nuget.containers.config
cp /home/vscode/.nuget/nuget.containers.config /home/vscode/.nuget/NuGet/NuGet.Config

# 3. Mirror the reseller/ directory structure so relative paths resolve.
#    Clone if missing, then fast-forward only if clean. Never rm -rf an existing
#    Codespace checkout because that destroys uncommitted work.
mkdir -p /workspaces/reseller/capabilities
bash .devcontainer/sync-repos.sh || true
