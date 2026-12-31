#!/usr/bin/env bash
# Fast per-start tasks: sync sibling repos and trust certs.
# All container images are preloaded during the prebuild (onCreateCommand);
# Aspire's AppHost handles its own ImagePullPolicy.Always layer check at
# container start, so no startup docker pull is needed here.
set -uo pipefail

bash .devcontainer/sync-repos.sh || true

dotnet dev-certs https --trust || true

echo "Post-start setup complete"
echo "If Aspire containers are already running from a previous session, restart them to use newly pulled images."
