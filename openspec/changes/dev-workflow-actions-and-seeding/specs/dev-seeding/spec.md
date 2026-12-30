# Spec Delta: Development Seeder (`dev-seeding`)

## Purpose

Defines how the holistic development seeder in `reseller/dev-seeding` prepares starter data. Workflow orchestration (when the seeder runs, the `--Seed` switch, and dashboard commands) is specified under `aspire-capability-architect`.

The seeder exists so a freshly migrated development database can show the current product path: sources, instructions, a sample campaign, and optionally one qualified listing recorded in the achievement ledger. It is not a capability and it is not a test fixture.

## ADDED Requirements

### Requirement: Holistic Cross-Capability Seeding

The seeder MUST be one console process that references every capability `*.Data` project it seeds, including `SearchCampaign.Data` and `AchievementExchange.Data`, and later `Aquisition.Data` when that model exists. It MUST seed those DbContexts against the same SQL Server connection. It MUST NOT reference `capabilities/common` as a capability data project. Per-capability seed projects MUST NOT be required.

#### Scenario: Cross-domain identity is seeded consistently

- **WHEN** seeding creates a `QualifiedListingAchievement`
- **THEN** the seeder creates or reuses the referenced Campaign and Listing rows first, captures their generated IDs, and inserts the achievement in the same consistent boundary
- **AND** because the ledger has no foreign key, the seeder verifies that the referenced Campaign and Listing rows exist and fails if the invariant is broken

#### Scenario: Multiple capabilities are seeded by one orchestrator

- **WHEN** multiple capabilities provide starter data
- **THEN** one seeder run applies their data without requiring one capability to depend on another capability's seed project
- **AND** each capability continues to own its entities and DbContext

### Requirement: Configurable Seeding Levels

The seeder MUST read a `Seeding` section from App Configuration with a master `Enabled` switch and independently controllable levels, including `Baseline`, `SampleCampaign`, and `SampleActivity`. Unknown level keys MUST fail. `SampleActivity` MUST use a dedicated seed campaign and MUST NOT modify the Panasonic sample campaign.

#### Scenario: Enabled levels run

- **WHEN** `Seeding:Enabled` is true and selected levels are true
- **THEN** the seeder executes exactly those levels in order (`Baseline`, then `SampleCampaign`, then `SampleActivity`) and reports what it inserted or skipped

#### Scenario: Disabled levels are skipped

- **WHEN** a level is false or `Seeding:Enabled` is false
- **THEN** that level does not write data
- **AND** `Seeding:Enabled=false` results in a successful no-op

#### Scenario: Unknown level name fails fast

- **WHEN** the `Seeding` section contains an unrecognized level key
- **THEN** seeding fails with a clear diagnostic identifying the unknown level instead of silently skipping it

#### Scenario: Optional sample activity is enabled

- **WHEN** `Seeding.Levels.SampleActivity` is true and seeding runs
- **THEN** the seeder creates a dedicated seed campaign, listing, and achievement (or reuses them on re-run)
- **AND** it does not modify the Panasonic sample campaign or other developer data

### Requirement: Idempotent Re-Execution

Running the seeder more than once against the same database MUST NOT duplicate records or overwrite developer edits. The seeder MUST NOT migrate, call `HasData()`, `EnsureCreated()`, or `UseSeeding()` / `UseAsyncSeeding()`.

#### Scenario: Restarting against existing data

- **WHEN** the seeder runs against a database that was already seeded
- **THEN** starter records are not duplicated
- **AND** campaigns, listings, or achievements created or edited by the developer remain intact

#### Scenario: Schema is missing

- **WHEN** the seeder runs before migrations have created the capability schemas
- **THEN** it fails with a clear message that migrations must run first and does not create schema itself

### Requirement: Separation from Automated Tests

Creating a capability DbContext MUST NOT seed development data. Test projects keep their own fixtures and reset behavior.

#### Scenario: Seeding is not implicit in the data layer

- **WHEN** tests or runtime code create a DbContext
- **THEN** seeding does not run implicitly through migrations, `HasData()`, or `UseSeeding()` / `UseAsyncSeeding()`
- **AND** test fixtures retain their existing reset and seed behavior
