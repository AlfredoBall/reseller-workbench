#!/usr/bin/env bash
# Fast per-start tasks: sync sibling repos, pull moving images, trust certs.
# Do not start Aspire here; the developer runs aspire run when ready.
set -uo pipefail

bash .devcontainer/sync-repos.sh
bash .devcontainer/pull-moving-images.sh

dotnet dev-certs https --trust || true

echo "Post-start setup complete"
echo "If Aspire containers are already running from a previous session, restart them to use newly pulled images."
