# AI assistance for the reseller workspace

Start here. This folder is the navigation root for an assistant working in the reseller solution workbench. Read this file before editing reseller code, solution primitives, or OpenSpec.

The workspace file is `C:\repos\alfredoball-reseller\reseller-solution-workbench.code-workspace`.

`alfredoball-reseller` is a directory of repositories plus this folder. It is not one git repository.

## Repositories

Repo catalog: [repos.md](repos.md). It defines what counts as a repo root and lists every repo; the `.code-workspace` folder list is not the catalog.

| Workspace folder | Path | Role |
| --- | --- | --- |
| `workbench` | `C:\repos\alfredoball-reseller\workbench` | Assistant context: this file, `repos.md`, `openspec/`, and `workflows/`. |
| `reseller` | `C:\repos\alfredoball-reseller\reseller` | Reseller solution repos. Local guide: `reseller/AGENTS.md`. Architecture: `reseller/README.md`. |
| `solution-primitives` | `C:\repos\amiasea-enterprise-solution-primitives` | Shared Aspire host images and workflow packages. Local guide: `solution-primitives/AGENTS.md`. |
| `enterprise` | `C:\repos\amiasea-enterprise` | Separate enterprise repo. Leave it alone unless the task names it. |

## Where to go next

1. Business purpose, lifecycle, and capability status: the rest of this file.
2. How the solution is built, hosted, and debugged: `reseller/README.md`.
3. The repo you are about to change: its own `AGENTS.md` (under `reseller/`, `reseller/capabilities/<name>/`, or `reseller/aspire-capability-architect/<name>/`).
4. Planned behavior: `openspec/` in this folder. From `workbench`, run `openspec list` and `openspec status --change "<name>"`.
5. Running the AppHost + Playwright MCP workflow actions: `workflows/dev-workflow-actions.md`.

Do not treat `reseller/README.md` as the product vision, and do not copy architecture into OpenSpec specs.

## OpenSpec

There is one OpenSpec root, this folder. Specs and change deltas are segmented by the repository they change. The capability id is the folder name under `openspec/specs/` and under `openspec/changes/<name>/specs/`.

| OpenSpec id | Code it targets |
| --- | --- |
| `aspire-capability-architect` | `reseller/aspire-capability-architect` |
| `search-campaign` | `reseller/capabilities/search-campaign` |
| `capability-achievement-exchange` | `reseller/capabilities/capability-achievement-exchange` |
| `aquisition` | `reseller/capabilities/aquisition` |
| `common` | `reseller/capabilities/common` (shared libraries, not a capability) |
| `dev-seeding` | `reseller/dev-seeding` |
| `dev-workflow-actions` | No repo yet. Cross-capability UI driver via Playwright MCP + Chrome extension. See `workflows/dev-workflow-actions.md`. Change archived as `2026-12-30-dev-workflow-actions`; main spec at `openspec/specs/dev-workflow-actions/spec.md`. |

`openspec/specs/<id>/spec.md` is behavior that is already true. `openspec/changes/<name>/` is one planned change: proposal, spec deltas, design, and tasks. The active change is `dev-workflow-actions-and-seeding`.

When working a change:

- Keep `tasks.md` current. Mark a task `[x]` when it is finished.
- Specs and deltas describe domain and user-visible behavior (UI, API, or developer-facing workflow). Database shape, host wiring, and coding patterns stay in `reseller/README.md`, project READMEs, and `AGENTS.md` files.
- When a change is implemented and checked, archive it. Archiving merges the deltas into `openspec/specs/` and moves the change to `openspec/changes/archive/`. That folder is the history. Active `changes/` stays limited to work that is not finished.
- `capabilities/common` is not a capability. `aquisition` is spelled without a `c` in the repo, namespaces, and config keys.

## Purpose

An automated, capability-driven platform for turning undervalued product listings into tracked, competitively priced resale inventory, from discovery through final sale and shipment.

Automate the sourcing and resale lifecycle, and keep a person in the loop where judgment, negotiation, or physical handling is required:

1. **Discover and evaluate** listings across marketplaces (Craigslist, eBay, and other configurable sources) and infer whether expected resale value covers total cost.
2. **Acquire and negotiate** qualified listings with strategy-driven playbooks, automated steps, and approval gates.
3. **Ship inbound** purchases through major carriers, integrated later with a Kiota client-generation pipeline.
4. **Intake and verify** received goods, reconciling estimated items with actual contents and condition.
5. **Manage inventory** of owned items, components, grades, and lifecycle status.
6. **Generate resale listings and price them competitively**, with eBay as the primary channel and room for a separate resale site.
7. **Track sales, outbound shipping, and inventory** from order capture through carrier fulfillment.

Capabilities are independent. They connect by recorded domain achievements, so a step can be reconciled when automation or a person arrives out of order.

```mermaid
flowchart LR
    subgraph Inbound["1. Sourcing and evaluation"]
        SRC["Listing sources"]
        SC["Search campaign"]
    end
    EX[("Achievement exchange")]
    subgraph Acquire["2. Acquisition"]
        AQ["Acquisition playbook"]
        SHIP_IN["Inbound shipping"]
    end
    subgraph Own["3. Ownership"]
        INT["Intake and verification"]
        INV["Inventory"]
    end
    subgraph Outbound["4. Resale and fulfillment"]
        LIST["Listing and pricing"]
        CH["Sales channels"]
        SALE["Sales and outbound shipping"]
    end
    SRC --> SC
    SC -->|"QualifiedListingAchievement"| EX
    EX -->|"Trigger or reconcile"| AQ
    AQ --> SHIP_IN
    SHIP_IN --> INT
    INT --> INV
    INV --> LIST
    LIST --> CH
    CH --> SALE
    SALE -.-> INV
```

A dedicated resale website may be a separate solution that consumes shared listing and inventory APIs.

### Capability stages

| Stage | Repo | Status |
| --- | --- | --- |
| Search and resale-value evaluation | `capabilities/search-campaign` | **Active.** Discovery, itemization, valuation, qualification, GraphQL, UI, Service Bus pipeline. |
| Achievement exchange | `capabilities/capability-achievement-exchange` | **Active.** SQL Server TPT ledger (`Exchange`), event feed, read-only Events and Qualified Listings UI. |
| Acquisition, negotiation, and approval | `capabilities/aquisition` | **In progress.** Reaction loop, playbook and approval services, inference-delegating agents. Persistence, API, and UI are scaffolded. |
| Inbound shipping | not created | **Planned.** Kiota clients for major carriers. |
| Intake and condition | not created | **Planned.** Turn estimated itemization into actual inventory and grades. |
| Inventory | not created | **Planned.** System of record for owned, verified items. |
| Resale listing and competitive pricing | not created | **Planned.** eBay first. |
| Sales and outbound shipping | not created | **Planned.** Orders, carrier fulfillment, inventory reconciliation. |

### Design principles

- Automate discovery, valuation, playbook routing, pricing, and carrier calls. Purchases, negotiation, exceptions, and physical verification can stop for a person.
- Listing sources and resale channels are pluggable.
- External carrier APIs are planned as Kiota clients. Internal capability APIs use generated GraphQL clients (StrawberryShake).
- Domain contracts separate a workflow from whether a decision is deterministic or delegated to an inference agent.
- Capabilities emit and react to achievements so bids, delays, partial intakes, and manual overrides stay consistent.

## Conventions that are easy to get wrong

- Active development uses Debug / `SolutionFile` mode. See `reseller/README.md`.
- Do not reference another capability's `.Data` project from production code. Use its `Contract` inside the worker hub, or its `GQL.Client` over GraphQL.
- Each capability owns its SQL schema and its own migrations history table.
- Do not hand-edit generated StrawberryShake code. Change `Operation` types and regenerate with `SchemaGenWorkflow`.
- MSBuild splits `-p:` values on `;`. Host entrypoints escape those lists as `%3B`.
- Wolverine message names are purpose-styled (`*Query`, `*RequestMessage`, noun-based registration and notification names). Avoid `Get*`, `Create*`, `Update*`.
- After an interrupted AppHost or test run, remove leftover Aspire containers and stray `testhost.exe` / `dotnet test` processes before rerunning. The container name patterns are in `solution-primitives/AGENTS.md`.

## Aspire CLI & Troubleshooting (for `workbench` workflow)

When starting the AppHost from `reseller\aspire-capability-architect\src\Amiasea.Aspire.Capability.Architect.AppHost`:

```
aspire run                                    # start AppHost (ResellerWorkflow auto-starts by default)
aspire run --Parameters:start-reseller-workflow false   # start AppHost with ResellerWorkflow auto-start disabled
aspire ps                                     # list running AppHosts
aspire resource reseller-workflow start --apphost <csproj-path> --non-interactive   # start ResellerWorkflow explicitly (if disabled)
aspire wait reseller-workflow --apphost <csproj-path> --non-interactive              # wait up to 120s for healthy
aspire describe ui --apphost <csproj-path> --non-interactive                          # get Blazor UI URL ("Blazor UI (Sourcing Entry)")
aspire logs hub --apphost <csproj-path> --non-interactive                             # check processing errors
aspire stop --apphost <csproj-path> --non-interactive                                 # stop AppHost
```

Common issue — `reseller-workflow` stuck in `Starting`:
- `litellm` may be `Unhealthy` due to missing/invalid `mock-responses.json` rules (every rule needs `"contains": [...]`; `listing-qualification` rule required).
- Fix: edit `reseller\aspire-capability-architect\lite-llm\mock-responses.json`, validate JSON, restart `mock-llm` then `hub`.

OpenSpec change lifecycle:

```
openspec list --json                # list active changes
openspec status --change <name> --json   # check artifact completion
openspec validate dev-workflow-actions --type change   # validate a change
openspec validate --specs                              # validate all main specs
openspec instructions archive --change <name> --json   # get archive inputs
```

Archive target naming: `YYYY-MM-DD-<change-name>` (e.g. `2026-12-30-dev-workflow-actions`). Archive copies delta specs into `openspec/specs/<capability>/spec.md`.

## Running tests

Do not run multiple `dotnet test` processes across different capabilities in parallel — doing so exhausts memory (OOM). Run tests sequentially, one capability at a time:

```
dotnet test <capability>/test/<project>/<project>.csproj --no-build
```

The devcontainer defaults `Amiasea__Capabilities__CapabilityFilterPattern` to empty, which means all capabilities are included (correct for a human-driven `aspire run` and for Playwright MCP workflows that need the full stack). When a test starts the AppHost (`AspireWorkflowTestFixture`), the value passed into that AppHost instance overrides the env var, so the fixture can scope the catalog to the capability under test. The regex is matched against the capability folder name in the `.slnx` (`search-campaign`, `capability-achievement-exchange`, `aquisition`), so it must account for that text — e.g. `(?i)achievement.*exchange` for the achievement exchange, not a bare `(AchievementExchange)` (the hyphen breaks a plain match). This cuts AppHost build time and memory when exercising a single capability. The filter narrows the catalog (see `reseller/README.md` → "CapabilityCatalog Mapping Rules"); it does not change which projects `dotnet test` builds directly.

If you must run more than one project, run them serially (one command completes before the next starts). After an interrupted test run, remove stray `testhost.exe` / `dotnet test` processes before rerunning.

### CapabilityFilterPattern plumbing

- `BaseTestFixture.cs` (`reseller/capabilities/common/src/Amiasea.Reseller.Common.Test`) adds a virtual `CapabilityFilterPattern => null` property and `GetAppHostArgs(IConfiguration)` which appends `--Amiasea:Capabilities:CapabilityFilterPattern=<regex>` when set. All 8 AppHost fixtures call `base.GetAppHostArgs(configuration)` and set their own `CapabilityFilterPattern` override.
- Fixture filters: Worker.Test `^search-campaign$|^capability-achievement-exchange$` (needs AchievementExchange worker for qualification); Processing/Ui/SearchCampaign `^search-campaign$`; AchievementExchange tests `^capability-achievement-exchange$`.
- `CapabilityCatalogOptions` maps from `Amiasea:Capabilities` config section; property is `CapabilityFilterPattern`.
- Filter affects AppHost catalog/runtime references only — migration projects/packages (`DataWorkflow.cs`) still see all capabilities from the catalog, which can cause cross-capability migration leakage when unfiltered.

### Codespace/devcontainer testing

- `devcontainer.json` `containerEnv` sets `Amiasea__Capabilities__CapabilityFilterPattern`, `SourceKind`, `FilePath`, and `NUGET_AUTH_TOKEN` (from `MULTI_ORG_TOKEN`). `remoteEnv` additionally forwards `NUGET_AUTH_TOKEN` so the VS Code C# debugger (F5 via `launchSettings.json`) inherits it — `containerEnv` alone is not enough for the debugger process.
- `sync-repos.sh` now discards uncommitted changes (`git reset --hard HEAD; git clean -fd`) before pulling, so sibling repos always fast-forward from GitHub. Previously it skipped repos with uncommitted changes, which left the codespace with stale code.
- `post-start.sh` runs `dotnet restore` (no private NuGet credentials in devcontainer); `update-content.sh` does not.
- `setup.sh` runs `dotnet dev-certs https --trust` — OpenSSL trust warning is expected and harmless.
- SQL Server (`DataWorkflow.cs`) needs `.WithEnvironment("ACCEPT_EULA", "Y")` and `.WithEnvironment("SA_PASSWORD", "Reseller_Dev_Password_123!")`. Without them, the container starts but Aspire marks it Unhealthy and migrations fail.
- SQL Server container reports "Unhealthy" in Aspire even when SQL Server itself reaches "Available" — likely a `SA_PASSWORD` vs `MSSQL_SA_PASSWORD` health check mismatch. Investigate `DataWorkflow.cs` health check config if the AppHost won't start.
- NuGet private package restore relies on the repo `NuGet.Config` (sources `github-amiasea` and `github-amiasea-enterprise-orchard` with `ClearTextPassword=%NUGET_AUTH_TOKEN%`) plus an exported `NUGET_AUTH_TOKEN`. Containers created by Aspire receive the token via `.WithEnvironment("NUGET_AUTH_TOKEN", ...)`; host projects read the repo `NuGet.Config` directly. `setup.sh` maps `MULTI_ORG_TOKEN` to `NUGET_AUTH_TOKEN` in `~/.bashrc`. When running `dotnet test` over `gh codespace ssh`, export `NUGET_AUTH_TOKEN` inline from `MULTI_ORG_TOKEN`.

### SearchCampaign Api.Test namespace

- Generated GraphQL client namespace is `Amiasea.Reseller.SearchCampaign.GQL.Client.GraphQL`, not `GL.Client.GraphQL`. Fix any `GL.Client.GraphQL` references to `GQL.Client.GraphQL`.

### Plain unit tests Quartz override

- Plain (non-AppHost) unit tests still override `Quartz:*:ReconcileCron` to `0/1 * * * * ?`. AppHost `appsettings.json` uses `0/5 * * * * ?` (every 5 seconds).

### Miscellaneous

- `CODESPACES=false` fix in `BaseTestFixture.cs:85-93` — disables Aspire Codespaces port forwarding when running tests inside the container, since they connect via localhost.
- `Amiasea.Aspire.Workflow.Contract` 1.0.11 supports `CapabilityFilterPattern`.
- `start-seed` AppHost parameter defaults true; `BaseTestFixture` passes `--Parameters:start-seed=false`.
