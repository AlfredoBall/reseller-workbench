# Proposal: Developer Workflow Actions & Environment Seeding

## Why

Developing across multiple capabilities (`search-campaign`, `capability-achievement-exchange`, and upcoming `aquisition` / downstream verticals) currently requires manually clicking through forms or relying on test fixtures just to get a usable environment with realistic state. Developers need two complementary, test-independent capabilities:

1. **Baseline environment seeding** that automatically prepares a newly started environment with enough reference and starter data for the application to be immediately usable after startup.
2. **Playwright-driven workflow actions** — a developer ergonomic tool (not a test suite) that exercises user-facing workflows across capabilities through the real UI to populate, advance, and inspect domain activity on demand, while naturally strengthening the UI's accessibility and locator clarity for later automated testing.

Both should stay tightly aligned with OpenSpec so every documented user-visible workflow has a clear, runnable representation.

## Targets

OpenSpec deltas for this change are split by the repository they affect:

- `dev-seeding` — the holistic seeder console (`reseller/dev-seeding`).
- `aspire-capability-architect` — `AppConfigurationWorkflow`, `SeedWorkflow`, and the `--Seed` switch (`reseller/aspire-capability-architect`).
- `dev-workflow-actions` — Playwright workflow actions. No repo yet. Follow-up after seeding. The actions drive the `search-campaign` and `capability-achievement-exchange` UIs.

Capability repos and `capabilities/common` are referenced by the seeder or exercised by later actions. This change does not add feature specs for those repos.

## What Changes

- **Add `dev-seeding` and AppHost orchestration** (`aspire-capability-architect`):
  - Use one holistic seeder, not per-capability seed projects. The seeder references every capability's `*.Data` project and seeds all DbContexts against the same SQL Server because cross-capability identities (`QualifiedListingAchievement.ListingId`/`CampaignId`) are plain integers without foreign keys.
  - Add an AppHost `SeedWorkflow` that runs after `DataWorkflow` migrations exit 0 and after App Configuration is ready. It is optional via AppHost input (`--Seed`), enabled by default in Development, and tests opt out by not activating it.
  - Add an `AppConfigurationWorkflow` that owns the App Configuration emulator, seeds `Agents`, `Quartz`, and a new `Seeding` section, and is shared by `ResellerWorkflow` and `SeedWorkflow`.
  - Drive seeding levels from an AppHost `appsettings.json` `Seeding` section (`Enabled`, `Levels.Baseline`, `Levels.SampleCampaign`, `Levels.SampleActivity`), consumed by App Configuration and read by the seeder.
  - Seeding is idempotent, migration-free (no migrations, `HasData()`, or `UseSeeding()`), preserves developer edits, and verifies Campaign → Exchange identity for seeded achievements because the ledger has no FK.
  - `SampleActivity` is off by default and, when enabled, creates a dedicated seed campaign/listing/achievement so it does not modify the Panasonic sample campaign.
  - Keep seeding separate from test fixtures and independent of schema migrations.

- **Add `dev-workflow-actions`** (no repo yet; follow-up):
  - Define named, composable, cross-capability **workflow actions** driven via Playwright against the running UI (e.g., configuring a campaign and source, kicking off a sourcing run, inspecting discovered listings, observing emitted achievement events and qualified listing ledger entries).
  - Expose these actions as an ergonomic developer tool runnable individually or as chained scenarios against a local environment (optionally headed/interactive for visual debugging or headless for rapid population).
  - Keep workflow actions aligned with OpenSpec scenarios so specs and executable developer flows reinforce each other.
  - Improve UI semantic labeling/accessibility only where needed so actions interact strictly through user-visible roles and labels (making future automated UI testing easier as a byproduct).

## Out of Scope

- Writing automated regression or CI test suites around workflow actions (automated testing is a later concern that reuses the hardened UI and action primitives).
- Implementing new business capabilities beyond what is currently active (`aquisition` UI/API, inbound shipping/Kiota, intake, inventory, resale listings, sales).
- Running seeding inside production deployments or mutating existing non-empty user data.
- Changing any existing GraphQL or REST API contracts unless an action genuinely exposes a missing user-facing UI capability.
- Using `CapabilityCatalog.SeedReferences` for this change; that role remains available for future per-capability/package seeding.
