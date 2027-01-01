#!/usr/bin/env bash
set -euo pipefail

# Temporarily disabled while validating customizations.codespaces.repositories.
# Classic PAT in ~/.git-credentials overrides scoped tokens and is not available
# during GitHub Prebuilds (non-user context). Re-enable if sibling repo
# cloning/pulling fails under customizations.
# git config --global credential.helper store
# echo "https://AlfredoBall:${MULTI_ORG_TOKEN}@github.com" > ~/.git-credentials

# 3. Mirror the reseller/ directory structure so relative paths resolve.
#    Clone if missing, then fast-forward only if clean. Never rm -rf an existing
#    Codespace checkout because that destroys uncommitted work.
mkdir -p /workspaces/reseller/capabilities
bash .devcontainer/sync-repos.sh || true

if [ -n "${MULTI_ORG_TOKEN:-}" ]; then
  grep -q 'export NUGET_AUTH_TOKEN=' /home/vscode/.bashrc 2>/dev/null || echo 'export NUGET_AUTH_TOKEN="$MULTI_ORG_TOKEN"' >> /home/vscode/.bashrc
fi
