#!/usr/bin/env bash
# Refresh checked-out content and warm NuGet cache during prebuild/incremental
# updates. Heavy Docker pulls stay in onCreateCommand/postStartCommand.
set -euo pipefail

bash .devcontainer/sync-repos.sh

dotnet restore /workspaces/reseller/aspire-capability-architect/src/Amiasea.Aspire.Capability.Architect.AppHost/Amiasea.Aspire.Capability.Architect.AppHost.csproj

echo "Content updated"
