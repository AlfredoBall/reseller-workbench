# Design: Developer Workflow Actions & EF Core Environment Seeding

## Overview

This change introduces two complementary, decoupled developer systems that slot into the existing `alfredoball-reseller` and `amiasea-enterprise-solution-primitives` architecture:

1. **Migration-free, holistic EF Core environment seeding** — one orchestrator seeds every capability DbContext against the same SQL Server instance, with config-driven levels, delivered through App Configuration and orchestrated by a dedicated Aspire `SeedWorkflow`.
2. **Playwright developer workflow actions** — a composable action runner (not a test project) that drives the live Blazor UI across capabilities via accessible ARIA roles/labels, keeping traceability with OpenSpec specs.

```mermaid
flowchart TB
    subgraph Startup["Environment Startup (Aspire AppHost)"]
        SQL["sql (Azure SQL)"]
        MIG["migrations\n(ef-migrations:latest)"]
        APP CFG["appconfiguration\n(AppConfigurationWorkflow)"]
        SEED["seed\n(SeedWorkflow)"]
        API["api"]
        UI["ui"]
        HUB["hub"]

        SQL --> MIG
        SQL --> SEED
        APP CFG --> SEED
        MIG --> SEED
        SEED -->|"baseline / sample levels"| SQL
        SEED -.->|"optional, when enabled"| API
        API --> UI
        SQL --> HUB
    end

    subgraph DevErgonomics["Developer Ergonomics (On Demand)"]
        OS["openspec/specs/*\n(Source of truth for\nuser-visible workflows)"]
        RUNNER["Playwright Workflow Actions CLI\n(dev-tools/workflow-actions)"]
        ACTIONS["Composable Action Modules\n• search-campaign/*\n• achievement-exchange/*\n• scenarios/full-sourcing-flow"]

        OS -.->|"1:1 traceability"| ACTIONS
        RUNNER --> ACTIONS
        ACTIONS -->|"Headed / Headless\nARIA roles & labels"| UI
    end
```

---

## Part 1: Migration-Free, Holistic EF Core Environment Seeding

### Why Holistic

The cross-capability edge here is **identity**, not a relational foreign key. `QualifiedListingAchievement.ListingId` and `CampaignId` are plain integers with no FK to `Campaign.Listings`/`Campaign.SearchCampaigns` (`AchievementConfiguration.cs:42-50`). A Campaign-only seeder cannot produce a valid Exchange row, and an Exchange-only seeder cannot know the Campaign/Listing IDs. A single orchestrator that opens every capability DbContext against the same `ConnectionStrings__reseller` is the only place that can create parents, capture generated IDs, and insert children in one consistent boundary.

Schema isolation is preserved: Campaign data stays in the `Campaign` schema, Exchange data in `Exchange`, and no cross-schema foreign keys are introduced. The seeder is developer tooling, not runtime code loaded into `hub`/`api`/`ui`, so it does not violate the existing no-cross-capability `.Data` production-reference rule.

### Components

1. **`dev-seeding` repository — holistic seeder console**
   - Standalone .NET console project (`Amiasea.Reseller.Seeding`) outside the capability `.slnx` files.
   - References `Amiasea.Reseller.SearchCampaign.Data` and `Amiasea.Reseller.AchievementExchange.Data` (and later `Aquisition.Data` when implemented). It does not reference `capabilities/common`; that folder is shared libraries, not a capability. Seed content should make the current path demonstrable: discovery, itemization, valuation, qualification, and the achievement handoff. The product purpose for that path is `workbench/AGENTS.md`.
   - Reads the SQL connection string and the App Configuration connection string, resolves the `Seeding` section from App Configuration, and runs the enabled levels.
   - No migrations, no `EnsureCreated`, no `HasData()`, no `UseSeeding()`/`UseAsyncSeeding()` in any DbContext.
   - The AppHost runs this project through the `SeedWorkflow` (development uses a project reference/path; a packaged tool/image is the release/LockFile follow-up).

2. **`AppConfigurationWorkflow` (AppHost `Workflows`)**
   - Owns the Azure App Configuration emulator, including the HMAC/access-key emulator settings currently used by `ResellerWorkflow`.
   - Seeds the `Agents`, `Quartz`, and new `Seeding` sections from the AppHost configuration into the emulator.
   - Exposes the App Configuration resource/connection string to dependent workflows.
   - Extracting it means `SeedWorkflow` can depend on App Configuration without starting API/UI/hub.

3. **`SeedWorkflow` (AppHost `Workflows`)**
   - Keyed `"seed"`, interactive, with `AutoStart` controlled by the AppHost `--Seed` input (default true in Development, false otherwise).
   - Constructor-injects `DataWorkflow` and `AppConfigurationWorkflow`, so `WorkflowEngine` orders it after migrations exit 0 and App Configuration is seeded.
   - Runs the `dev-seeding` console project with `SQL_CONNECTION_STRING` and the App Configuration connection string, waits for exit 0, and reports inserted/skipped counts.
   - Registers a dashboard command to re-run seeding on demand.
   - An interactive **Reset & Seed** command is proposed below and is not part of the spec until the open decisions are closed.
   - When enabled, `ResellerWorkflow` adds a `WaitForWorkflow<SeedWorkflow>("seed")` dependency so the app waits for baseline data before API/UI are considered ready. When disabled, there is no dependency edge; `SeedWorkflow` may remain registered but not auto-started for manual re-run.

4. **`DataWorkflow`** — unchanged: SQL Server, then migrations; `SeedWorkflow` waits for it to reach `Running` (migrations exited 0).

### Configuration

`aspire-capability-architect/src/Amiasea.Aspire.Capability.Architect.AppHost/appsettings.json`:

```json
"Seeding": {
  "Enabled": true,
  "Levels": {
    "Baseline": true,
    "SampleCampaign": true,
    "SampleActivity": false
  }
}
```

- `Seeding:Enabled` is the seeder's master switch. If false, the seeder exits successfully without writing.
- `Seeding:Levels` selects individual seeding levels. Known levels are bound; unknown level keys fail fast so typos do not silently skip data.
- `--Seed false` (AppHost input) controls `SeedWorkflow` activation/default and the dependency edge. Default is true in Development and false otherwise. Tests pass `--Seed false` or otherwise do not start `SeedWorkflow`.
- The AppHost seeds `Seeding` into App Configuration alongside `Agents` and `Quartz`; the seeder reads the same section from App Configuration, giving one configuration source.

### Seeding Levels

| Level | Data | Notes |
| --- | --- | --- |
| `Baseline` | `SourceProvider` (`craigslist`, `ebay`), default `SourceConfig` per provider, active v1 `AnalysisInstruction` records for `Discovery`, `Itemization`, `Valuation`, `Qualification` | Campaign schema reference data. |
| `SampleCampaign` | Sample active campaign (modeled on `PanasonicCampaignSeed`), two `SearchTarget`s, one `CampaignSourceAssignment`, and `CampaignQuota` rows | Campaign schema; additive only. |
| `SampleActivity` | A dedicated seed campaign (`Seed Sample Activity - Qualified Listing`), one `Listing`, and one `QualifiedListingAchievement` with a deterministic correlation ID | Self-contained; does not depend on `SampleCampaign` or modify the Panasonic campaign. Demonstrates the Campaign → Exchange identity handoff. |

Execution order is `Baseline` → `SampleCampaign` → `SampleActivity`. Each level runs in its own transaction. A failure in `Baseline` or `SampleCampaign` is fatal and rolls back that level. A failure in an explicitly enabled `SampleActivity` is also fatal, but previously committed levels remain; the process exits nonzero with a clear diagnostic. This keeps level failures isolated while still surfacing configuration/data problems.

### Idempotency and Edit Preservation

- Seeding uses natural-key existence checks and inserts only missing rows; it never updates or overwrites existing rows.
- Existing unique indexes are respected (`SourceProvider.Code`, `CampaignSourceAssignment` pair, `CampaignQuota` tuple). Where no unique index exists (for example `SearchCampaign.Name`, `SourceConfig.Name`, `AnalysisInstruction`), the seeder checks for the natural key before inserting and does not assume concurrent writers; one seeder instance is the contract.
- `SampleCampaign` reuses an existing campaign by name and adds only missing targets/assignments/quotas; it does not rewrite edited campaign fields.
- `SampleActivity` reuses a dedicated campaign/listing by natural key and an achievement by deterministic `CorrelationId`; it does not overwrite edited sample rows.
- After inserting a sample achievement, the seeder verifies that the referenced `Campaign` and `Listing` rows exist in the Campaign DbContext. Because there is no FK, this application-level check is the consistency guard.

### Transaction and Failure Behavior

- Campaign-only levels (`Baseline`, `SampleCampaign`) use one DbContext and one transaction.
- `SampleActivity` uses a shared SQL connection and both DbContexts in one transaction so the Campaign parent rows and Exchange achievement commit atomically. If the shared-connection/transaction approach is not available in the target EF Core version, fall back to per-context transactions plus the post-insert verification and a clear failure; do not leave a dangling achievement uncommitted silently.
- The seeder does not run DDL. If the schema is missing, it fails with a message indicating that migrations must run first; `SeedWorkflow` depends on `DataWorkflow` for that ordering.
- The seeder logs per-entity inserted/skipped counts and exits `0` on success or nonzero on failure. Aspire surfaces the seeder logs and the `SeedWorkflow` failure state.

### App Configuration Delivery

`AppConfigurationWorkflow` owns the emulator and seeds `Agents`, `Quartz`, and `Seeding` from the AppHost configuration. `ResellerWorkflow` injects it instead of creating/seeding the emulator locally. `SeedWorkflow` injects it and passes its connection string to the seeder. This gives the seeder the same `Seeding:*` keys the runtime uses, without coupling it to API/UI/hub startup.

### AppHost Input and Test Opt-Out

- `--Seed true|false` controls whether `SeedWorkflow` is auto-started and whether `ResellerWorkflow` waits on it. Default: true in Development, false otherwise.
- When disabled, `SeedWorkflow` can remain registered with `AutoStart = false` for manual dashboard re-runs, but `ResellerWorkflow` has no dependency edge and tests do not start it.
- Test fixtures keep full control via their existing `ResetAsync()`/fixture behavior and by not activating `SeedWorkflow`. No seed logic belongs in DbContext configuration or test fixtures.

### CapabilityCatalog Seed Role

`CapabilityCatalog.SeedReferences` is **not** used for this change. The holistic seeder is referenced/run directly by `SeedWorkflow`. The `seed` role remains available in the contract for future per-capability or package-based seeding use cases.

### Release / LockFile Note

Development runs the seeder directly from `dev-seeding`. Release/LockFile promotion should package the seeder (tool image or NuGet package) and wire it into the LockFile path; that is a follow-up and does not change the development design.

### Failure Modes

- SQL unavailable or migrations not applied: seeder fails clearly; `SeedWorkflow` reaches `FailedToStart`; when enabled, `ResellerWorkflow` waits and reports the failure.
- App Configuration unavailable: `AppConfigurationWorkflow`/`SeedWorkflow` fails before seeding.
- One level fails: committed levels remain; the failing level rolls back; exit code is nonzero and the dashboard/logs identify the level and entity.
- Seeder process crash: nonzero exit/`FailedToStart`; logs are available in the Aspire dashboard.

---

## Part 2: Playwright Developer Workflow Actions

### Design Philosophy

- **Developer ergonomics first, testing second**: actions live in a dedicated tool outside `test/` projects (e.g., `dev-tools/workflow-actions/`), never executed by `dotnet test`.
- **Single-language choice**: .NET console CLI (`Microsoft.Playwright`) is recommended so the workspace stays on one SDK/runtime and action helpers can be reused by future UI tests. Node/TypeScript remains the alternative.
- Playwright codegen can be used to sketch flows, then cleaned into role/label-based action methods.

### Proposed Directory Structure

```text
dev-tools/
└── workflow-actions/
    ├── Amiasea.Reseller.WorkflowActions.csproj     # Exe, Microsoft.Playwright
    ├── Program.cs                                  # CLI: list | run <action|scenario> [--url] [--headed] [--slow-mo]
    ├── Core/
    │   ├── IWorkflowAction.cs
    │   ├── WorkflowContext.cs
    │   └── WorkflowRunner.cs
    ├── Capabilities/
    │   ├── SearchCampaign/
    │   └── AchievementExchange/
    └── Scenarios/
        └── FullSourcingToExchangeScenario.cs
```

### Shared Action Contract

Each action declares `Name`, `Capability`, `OpenSpecRef`, `Description`, and `ExecuteAsync(WorkflowContext, CancellationToken)`. `WorkflowContext.SharedState` lets composed scenarios pass runtime IDs/names between actions.

### UI Interaction Contract

- Use `GetByRole`, `GetByLabel`, and `GetByText`; never CSS/XPath/`data-testid` hacks.
- Use web-first assertions/condition-based polling; no fixed `Task.Delay` sleeps.
- If a control lacks a usable accessible label/role, fix the UI markup as part of the action, strengthening accessibility for future tests.

### Relationship to Seeding and OpenSpec

| Concern | Primary Role | Runs When | Coupled to Tests? |
| --- | --- | --- | --- |
| Data Seeding (`dev-seeding`) | Baseline reference/starter data and optional sample activity | Automatically after migrations when `SeedWorkflow` is enabled | **No** — tests opt out and control their own data |
| Workflow Actions (`dev-tools/workflow-actions`) | Developer ergonomic UI flows across capabilities | On demand, headed or headless | **No** — future tests may reuse helpers/hardened UI |
| OpenSpec | Source of truth for user-visible behavior | Reviewed before/with changes | Complementary |

### Proposed interactive Reset & Seed

This command is not specified yet. The working notes that produced it are recorded here.

`SeedWorkflow` would expose one dashboard command, **Reset & Seed**, available when the workflow is not running (the same visibility as the start command). Auto-start would not prompt. It would keep using the App Configuration `Seeding` defaults.

Inputs, prefilled from `Seeding.Levels`:

| Input | Default | Meaning |
| --- | --- | --- |
| `WipeDatabase` | false | When true, reset the database before seeding. Scope is undecided. |
| `ConfirmWipe` | false | Required to be true when `WipeDatabase` is true. Otherwise the command fails with a clear message. |
| `Baseline`, `SampleCampaign`, `SampleActivity` | current App Configuration values | Levels for this run only. |

Proposed wipe behavior, if a full database reset is chosen: stop using the application first (the command does not stop `ResellerWorkflow` by itself, because `SeedWorkflow` must not depend on it). `DataWorkflow` gains `ResetDatabaseAsync`, which connects to `master`, drops and recreates `reseller` with rollback of existing connections, then starts the migrations resource and waits for exit 0. `SeedWorkflow` then runs `dev-seeding` with the selected levels. The application stays stopped. Overrides are not written back to `appsettings.json` or App Configuration.

The alternative wipe is data-only: delete application rows and keep the schema, with no migration rerun.

Command registration constraint: `WorkflowResource.ResourceBuilder` is `internal` in `Amiasea.Aspire.Workflow.Contract`, and the AppHost references that package rather than the project. The start command can carry this input form without a contract change, and it is hidden while the workflow is `Running`. An always-visible second command needs a new protected helper on `WorkflowResource`, a contract package release, and a version bump in the AppHost.

### Open Decisions / Deferred

Seeding decisions that are resolved: holistic orchestrator, `dev-seeding` seeder, `SeedWorkflow` in the AppHost, App Configuration extraction, config-driven levels, on-by-default in Development with test opt-out, and app wait-when-enabled. The Playwright runtime (.NET vs Node) and the first action set remain to be confirmed when that work starts.

Reset & Seed is not resolved:

1. Wipe scope: drop and recreate `reseller` and rerun migrations, or delete rows and keep the schema.
2. Override persistence: runtime-only (proposed), or write the chosen levels back to App Configuration.
3. Command surface: reuse the start command when the workflow is stopped (no contract change), or add a protected command helper to `aspire-workflow-contract` and ship a new package.

---

## Open Decisions Recorded (Resolved for Seeding)

1. **Seeding execution host**: `SeedWorkflow` in the AppHost runs the `dev-seeding` console project after migrations; a packaged tool/image is the release follow-up. The `CapabilityCatalog` seed role is not used.
2. **Sample AchievementExchange baseline**: off by default; enabled through the `Seeding.Levels.SampleActivity` level. When enabled it uses a dedicated seed campaign/listing/achievement, not the Panasonic campaign.
3. **Workflow actions runtime**: deferred; .NET `Microsoft.Playwright` remains the recommendation.
4. **Test-time seeding toggle**: tests opt out by not activating `SeedWorkflow` (`--Seed false` or not starting it); `Seeding:Enabled=false` is the seeder-level master switch.
5. **App Configuration delivery**: extracted into `AppConfigurationWorkflow`; `SeedWorkflow` and `ResellerWorkflow` depend on it.
6. **Reset & Seed**: not resolved. See the open decisions above. Do not implement a wipe until wipe scope, override persistence, and the command surface are chosen.