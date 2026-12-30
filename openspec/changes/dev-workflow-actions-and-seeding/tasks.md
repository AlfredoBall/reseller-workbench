# Tasks: Developer Workflow Actions & Environment Seeding

> Seeding is planned first. Playwright workflow actions remain a separate follow-up.

## 1. Finalize Seeding Design

- [x] Holistic seeder across all capability DbContexts (no per-capability seed projects).
- [x] `SeedWorkflow` in `aspire-capability-architect/.../AppHost/Workflows`, optional via `--Seed`, on by default in Development.
- [x] `AppConfigurationWorkflow` extraction; `Seeding` section in AppHost `appsettings.json`, seeded into App Configuration and read by the seeder.
- [x] Levels: `Baseline`, `SampleCampaign`, `SampleActivity` (`SampleActivity` off by default, dedicated seed campaign).
- [x] Tests opt out by not activating `SeedWorkflow`; no seeding in DbContext/test fixtures.

## 2. Extract AppConfigurationWorkflow

- [x] Create `AppConfigurationWorkflow` in the AppHost `Workflows` folder; own the App Configuration emulator and its HMAC/access-key settings.
- [x] Move `Agents`/`Quartz` seeding into `AppConfigurationWorkflow`; add `Seeding` to the seeded sections.
- [x] Refactor `ResellerWorkflow` to inject/use `AppConfigurationWorkflow` instead of creating/seeding the emulator locally.
- [x] Register `AppConfigurationWorkflow` (keyed `"appconfiguration"`) and make `ResellerWorkflow` depend on it.

## 3. Create the dev-seeding Holistic Seeder

- [x] Create the `dev-seeding` console project (`Amiasea.Reseller.Seeding`) referencing `SearchCampaign.Data` and `AchievementExchange.Data` (and later `Aquisition.Data`).
- [x] Read `SQL_CONNECTION_STRING` and the App Configuration connection string; load the `Seeding` section from App Configuration; fail on unknown level keys.
- [x] Implement `Baseline`: `SourceProvider` (`craigslist`, `ebay`), default `SourceConfig`s, active v1 `AnalysisInstruction`s for the four kinds.
- [x] Implement `SampleCampaign`: Panasonic campaign, two targets, one source assignment, and quotas, using natural-key existence checks and no updates.
- [x] Implement `SampleActivity`: dedicated seed campaign, listing, and `QualifiedListingAchievement` with deterministic correlation ID; off by default.
- [x] Use natural keys, per-level transactions, and no updates/overwrites; handle existing unique indexes and absent unique indexes safely.
- [x] For `SampleActivity`, use a shared connection/transaction across both DbContexts (or documented fallback) and verify Campaign/Listing references after insert because there is no FK.
- [x] Log inserted/skipped counts per level/entity; exit 0 on success, nonzero on failure; clear message when the schema is not migrated.
- [x] Do not add migrations, `HasData()`, `EnsureCreated()`, or `UseSeeding()`/`UseAsyncSeeding()`.

## 4. Add and Wire SeedWorkflow

- [x] Create `SeedWorkflow` in the AppHost `Workflows` folder; inject `DataWorkflow` and `AppConfigurationWorkflow`; key it `"seed"`; make it interactive.
- [x] Run the `dev-seeding` project with `SQL_CONNECTION_STRING` and the App Configuration connection string; wait for exit 0; surface logs/failure state.
- [x] Add a dashboard command to re-run seeding on demand.
- [x] Register `SeedWorkflow` with `AutoStart` from the `--Seed` input (default true in Development, false otherwise); add `WaitForWorkflow<SeedWorkflow>("seed")` to `ResellerWorkflow` only when enabled.
- [x] When disabled, leave `SeedWorkflow` registered but not auto-started (manual re-run possible) and ensure no dependency edge affects tests.
- [x] Add the `Seeding` section to `appsettings.json` (and Development overrides as needed); ensure App Configuration seeds it.
- [x] Do not implement Reset & Seed until `design.md` records a choice for wipe scope, override persistence, and command surface (start command only, or a new `WorkflowResource` helper plus a contract package release).

## 5. Verify Seeding Behavior

- [x] Build the AppHost, `dev-seeding`, and affected capability projects.
- [x] Start with seeding enabled on a fresh database; confirm baseline and sample campaign data are present and the UI is usable.
- [x] Run seeding twice; confirm zero duplicates and preserved edits (including an edited seeded campaign).
- [x] Run with `SampleActivity` enabled; confirm the dedicated campaign/listing/achievement exists and cross-domain references verify.
- [x] Run with `SampleActivity` disabled; confirm no sample achievement is created.
- [x] Run with an unknown level key; confirm fast failure with a clear diagnostic.
- [x] Run with `--Seed false` / `Seeding:Enabled=false`; confirm no seeding and test-style startup without the dependency edge.
- [x] Confirm test fixtures still control their own data and do not implicitly seed.

## 6. Documentation & Follow-Up

- [x] Update `README.md` with the `Seeding` config, `--Seed` behavior, `SeedWorkflow`/dashboard re-run, and the `dev-seeding` layout.
- [x] Update `tasks.md`/OpenSpec as implementation progresses; remove or mark completed planning-only language.
- [x] Note the release/LockFile follow-up (package the seeder or add a seeder image) and that `CapabilityCatalog.SeedReferences` remains unused for now.
