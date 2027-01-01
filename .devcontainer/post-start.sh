#!/usr/bin/env bash
# Fast per-start tasks: sync sibling repos and trust certs.
# All container images are preloaded during the prebuild (onCreateCommand);
# Aspire's AppHost handles its own ImagePullPolicy.Always layer check at
# container start, so no startup docker pull is needed here.
set -uo pipefail

bash .devcontainer/sync-repos.sh || true

dotnet dev-certs https --trust || true

# Re-create sqldb if it is still bound to 127.0.0.1 (bridge containers cannot
# reach a loopback-only publish). Reusing an already-0.0.0.0 instance preserves data.
if ! docker port sqldb 2>/dev/null | grep -q '0.0.0.0:1433'; then
  docker rm -f sqldb >/dev/null 2>&1 || true
  docker run --name sqldb --memory 2g --cpus 2 -e ACCEPT_EULA=Y -e "MSSQL_SA_PASSWORD=YourStrongPassword!" -p 1433:1433 -d mcr.microsoft.com/mssql/azure-sql-db-server:latest
fi

mkdir -p /home/vscode/.nuget/NuGet
cp /home/vscode/.nuget/nuget.containers.config /home/vscode/.nuget/NuGet/NuGet.Config 2>/dev/null || true

echo "Post-start setup complete"
echo "If Aspire containers are already running from a previous session, restart them to use newly pulled images."
