# Developer Workflow: Run Workflow Actions via Playwright MCP

This document tells AI assistants how to start the reseller AppHost, trigger the ResellerWorkflow, connect Playwright MCP to the live Blazor UI, and run developer workflow actions. It is designed to be followed step by step by an AI assistant operating in combination with a human using the Playwright Chrome extension.

## Prerequisites

### Environment variables

The following user-level environment variable must be set before starting:

```
Amiasea__Capabilities__FilePath=C:\repos\alfredoball-reseller\reseller\capabilities\search-campaign\capability.slnx;C:\repos\alfredoball-reseller\reseller\capabilities\capability-achievement-exchange\capability.slnx;C:\repos\alfredoball-reseller\reseller\capabilities\aquisition\capability.slnx
```

Also required (via user secrets or environment):
- `Parameters:nuget-config-path` → `C:\Users\alfre\.nuget\nuget.containers.config`

### Cleanup after interrupted runs

After an interrupted AppHost or test run, remove leftover Aspire containers and stray processes before rerunning (container name patterns: `sql-*`, `messaging-*`, `migrations-data-*`, `api-*`, `ui-*`, `appconfig-*`, `tunnel-proxy-*`, and `hub`, `litellm`, `mock-llm` if orphaned). See `solution-primitives/AGENTS.md` for exact container name patterns.

## Step 1: Start the AppHost

From `C:\repos\alfredoball-reseller\reseller\aspire-capability-architect\src\Amiasea.Aspire.Capability.Architect.AppHost`, run:

```
aspire run
```

or equivalently:

```
dotnet run --project Amiasea.Aspire.Capability.Architect.AppHost.csproj
```

The AppHost registers:
- `DataWorkflow("data")` — AutoStart = true (SQL Server emulator + migrations, provides connection strings to AppConfiguration via resource reference — does not block startup)
- `AppConfigurationWorkflow("appconfiguration")` — AutoStart = true (App Configuration emulator + Agents/Quartz/Seeding seeding — provides connection string to seeding, does not block ResellerWorkflow)
- `ResellerWorkflow("reseller-workflow")` — Interactive only (AutoStart = true by default)
- `SeedWorkflow("seed")` — Interactive only (dev-seeding console, runs independently — does not block ResellerWorkflow hub startup)

### Controlling ResellerWorkflow auto-start

`ResellerWorkflow` is `IsInteractive = true`, `AutoStart = true` by default — it starts automatically when the AppHost launches. Human users don't need to start it manually.

- **Default (no argument):** `ResellerWorkflow` auto-starts.
- **Opt out:** Pass `--Parameters:start-reseller-workflow false` when launching the AppHost:

  ```
  aspire run --Parameters:start-reseller-workflow false
  ```

  or:

  ```
  dotnet run --project Amiasea.Aspire.Capability.Architect.AppHost.csproj -- --Parameters:start-reseller-workflow false
  ```

  Tests should either pass this argument or fix their fixtures to wait for logical readiness, not just started/healthy state. The API and UI have fallback and transport error handling, so they can start before migrations/seeding complete and will self-heal as dependencies come up.

If opted out, start it explicitly from the Aspire Dashboard or via CLI:

```
aspire resource reseller-workflow start --apphost <csproj-path> --non-interactive
aspire wait reseller-workflow --apphost <csproj-path> --non-interactive
```

### Startup dependencies

ResellerWorkflow does NOT wait for:
- Database Running state (API/UI probe health themselves via /health and retries)
- Migrations completion
- Seeding completion (SeedWorkflow runs independently — does not block ResellerWorkflow hub startup)

ResellerWorkflow DOES wait for (when `StartMessagingAndHub` is true):
- Service Bus emulator Running
- `messaging`, `appconfiguration`, `mock-llm` then `litellm` healthy (in parallel)
- Hub Running and healthy

## Step 2: Trigger ResellerWorkflow (only if auto-start is disabled)

If you passed `--Parameters:start-reseller-workflow false`, ResellerWorkflow will be in `NotStarted` state. Start it explicitly:

1. Open the Aspire Dashboard (default: `https://localhost:17150` or `http://localhost:15086`).
2. Find the `reseller-workflow` resource row.
3. Click **Start** on the `reseller-workflow` resource.

Or via CLI:

```
aspire resource reseller-workflow start --apphost <csproj-path> --non-interactive
aspire wait reseller-workflow --apphost <csproj-path> --non-interactive
```

What ResellerWorkflow does on start:
1. Starts `api` (if enabled) — exposes `/health` and `/graphql/{schemaName}`.
2. Starts `ui` (if enabled) — tolerates unhealthy `api`; pages retry automatically.
3. If `StartMessagingAndHub` is true: starts `messaging` (Service Bus emulator).
4. Waits in parallel for `messaging`, `appconfiguration`, `mock-llm` then `litellm` (if enabled) to be healthy.
5. Starts `hub` and waits until running and healthy.


## Step 3: Wait for Readiness

Before connecting Playwright MCP, confirm these resources are `Running` and healthy in the Aspire Dashboard:

| Resource | Endpoint | Purpose |
|---|---|---|
| `sql` | — | SQL Server emulator (`reseller` database) |
| `appconfig` | — | App Configuration emulator (seeded with Agents/Quartz/Seeding) |
| `messaging` | — | Service Bus emulator (5 queues) |
| `api` | `/health`, `/graphql/search-campaign` | ASP.NET Core API |
| `ui` | — | Blazor UI (displayed as "Blazor UI (Sourcing Entry)") |
| `hub` | — | Worker hub |

The UI resource gets a one-click URL in the Aspire Dashboard row labeled **"Blazor UI (Sourcing Entry)"** pointing at `<blazor-ui-url>/campaigns`. Use this URL (or your already-authenticated open Chrome tab) as the Playwright MCP target.

## Step 4: Connect Playwright MCP Chrome Extension

The Playwright Chrome extension must be installed and paired with the MCP server via `PLAYWRIGHT_MCP_EXTENSION_TOKEN`:

1. Click the Playwright MCP extension icon in Chrome's toolbar to copy its `PLAYWRIGHT_MCP_EXTENSION_TOKEN`.
2. Configure the MCP server in Kilo Code / Cursor / your AI assistant:
   - Command: `npx @playwright/mcp@latest --extension`
   - Environment: `PLAYWRIGHT_MCP_EXTENSION_TOKEN=<token>`
3. First-time tab approval: when the AI runs its first Playwright tool (`browser_navigate` or `browser_snapshot`), the Chrome extension either attaches directly to your active tab or prompts you once to pick which open Chrome tab to share. After approval, the session stays connected.

Optional: pin a dedicated Chrome dev profile by adding `--profile-dir-name=Profile 1` to the MCP command array.

## Step 5: Run Workflow Actions

Workflow action files live in `workbench/openspec/specs/<capability>/WORKFLOWS.md`:

- `workbench/openspec/specs/search-campaign/WORKFLOWS.md` — CreateSearchCampaign, EnableCampaign, AddSourceAssignment, StartSourcingRun
- `workbench/openspec/specs/capability-achievement-exchange/WORKFLOWS.md` — ViewQualifiedListings, VerifyAchievement

End-to-end scenario:
- `workbench/workflows/full-sourcing-to-exchange.md` — 6-step chained flow across both capabilities

To run an action, the AI assistant:
1. Calls `browser_navigate` to the Blazor UI URL (from Aspire Dashboard or open tab).
2. Calls `browser_snapshot` to read the live ARIA tree.
3. Calls `browser_click` / `browser_fill` / `browser_select_option` using accessible role, `<label>`, or link text only — never CSS/XPath/`data-testid`.
4. Repeats for each step in the workflow file.

Workflow actions are never executed by `dotnet test`. Capability test fixtures control their own data and do not invoke workflow files.

## Step 6: Stop / Cleanup

When done:
1. Stop `reseller-workflow` from the Aspire Dashboard (or let the session end).
2. Stop the AppHost process (`Ctrl+C` or `aspire stop`).
3. Clean up leftover containers if the run was interrupted (see Prerequisites).

## Troubleshooting

### ResellerWorkflow won't transition from "Starting"

`ResellerWorkflow` waits for `litellm` (LiteLLM Proxy) to become healthy before starting `hub`. If `litellm` stays `Unhealthy`:

```
aspire logs litellm --apphost <apphost-path> --non-interactive
aspire logs hub --apphost <apphost-path> --non-interactive
```

Common cause: `mock-llm` mock rules not loaded. Fix:

1. Edit `reseller\aspire-capability-architect\lite-llm\mock-responses.json` — every rule must have a `"contains": [...]` array; missing `listing-qualification` rule causes `No mock rule matched request` errors.
2. Validate JSON: `python -c "import json; json.load(open(r'<path>\mock-responses.json'))"`
3. Restart mock-llm: `aspire resource mock-llm restart --apphost <apphost-path> --non-interactive`
4. Confirm: `aspire logs mock-llm --apphost <apphost-path> --non-interactive | findstr "loaded"` → should show `loaded 6 rule(s)`
5. Restart hub: `aspire resource hub restart --apphost <apphost-path> --non-interactive`

### Trigger ResellerWorkflow from CLI (non-interactive)

```
aspire resource reseller-workflow start --apphost <apphost-path> --non-interactive
aspire wait reseller-workflow --apphost <apphost-path> --non-interactive   # wait up to 120s (max 180000ms timeout)
```

If `aspire resource ... start` hangs, run `aspire describe reseller-workflow --apphost <apphost-path> --non-interactive` separately to poll state.

### Resource health inspection

```
aspire describe ui --apphost <apphost-path> --non-interactive     # shows Blazor UI URL (e.g. http://localhost:50286/campaigns)
aspire logs hub --apphost <apphost-path> --non-interactive | findstr "error\|fail\|No mock"   # find processing errors
```

### Playwright MCP connection

The extension pairs via token handshake, not URL query params. If `browser_navigate` times out waiting for the extension:

1. Confirm `PLAYWRIGHT_MCP_EXTENSION_TOKEN` is set in `.kilo/kilo.jsonc` under `mcp.playwright.environment`.
2. Click the Playwright MCP extension icon in Chrome's toolbar to copy/re-confirm the token.
3. First `browser_navigate` or `browser_snapshot` prompts once to pick the open Chrome tab to share — after approval the session stays connected.

### Trace ID correlation

When an error appears in the Aspire Dashboard telemetry with a `traceid`, search hub/api logs for that trace ID:

```
aspire logs hub --apphost <apphost-path> --non-interactive | findstr <traceid>
aspire logs api --apphost <apphost-path> --non-interactive | findstr <traceid>
```

### Direct mock-llm test

Verify mock-llm responds (litellm port, with `fake-key`):

```python
import json, urllib.request
data = json.dumps({"model": "default", "messages": [{"role": "user", "content": '{"listing": {}}'}]}).encode()
req = urllib.request.Request("http://localhost:50290/v1/chat/completions", data=data, headers={"Content-Type": "application/json", "Authorization": "Bearer fake-key"})
resp = urllib.request.urlopen(req)
print(resp.read().decode()[:200])
```

Port 50290 is litellm (proxy); port 50285 is mock-llm (underlying gpt-zero). The hub calls litellm.

### "No routes can be determined for Boolean#..."

This is a Wolverine routing warning that can appear alongside successful processing. It is not by itself a failure; check for actual `Error` or `fail` lines in hub logs.

