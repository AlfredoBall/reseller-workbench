#!/usr/bin/env bash
# Fast per-start tasks: sync sibling repos, pull moving images, restore NuGet
# packages from the private feed, trust certs.
# NuGet restore runs here (not updateContentCommand) because the private feed
# credentials are available in live Codespace sessions only.
set -uo pipefail

bash .devcontainer/sync-repos.sh || true
bash .devcontainer/pull-moving-images.sh || true

if [ -f "/home/vscode/.nuget/nuget.containers.config" ]; then
  dotnet restore /workspaces/reseller/aspire-capability-architect/src/Amiasea.Aspire.Capability.Architect.AppHost/Amiasea.Aspire.Capability.Architect.AppHost.csproj --configfile /home/vscode/.nuget/nuget.containers.config || true
else
  echo "NuGet containers config not present; skipping dotnet restore" >&2
fi

dotnet dev-certs https --trust || true

echo "Post-start setup complete"
echo "If Aspire containers are already running from a previous session, restart them to use newly pulled images."
