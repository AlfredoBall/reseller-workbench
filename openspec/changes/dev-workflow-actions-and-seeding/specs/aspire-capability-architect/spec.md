# Spec Delta: Seeding Orchestration (`aspire-capability-architect`)

## Purpose

Defines how the reseller AppHost runs development seeding. What the seeder writes is specified under `dev-seeding`. This AppHost does not embed seed rows.

An interactive wipe-and-reseed dashboard command is discussed in `design.md` and is not a requirement of this delta until the open wipe and persistence decisions are closed.

## ADDED Requirements

### Requirement: Automatic Post-Startup Seeding

When the development environment starts and `SeedWorkflow` is enabled, the AppHost MUST run the `dev-seeding` console after migrations complete and App Configuration is ready, before the application is treated as ready for interaction.

#### Scenario: Fresh environment startup

- **WHEN** a developer starts the solution in Development with seeding enabled on a fresh, empty database
- **THEN** `SeedWorkflow` runs after `DataWorkflow` migrations exit 0 and App Configuration is ready
- **THEN** the seeder populates starter data without a test suite or a manual script
- **AND** opening the application UI shows usable starter records (source providers, configurations, analysis instructions, and a sample active search campaign)

#### Scenario: Seeding runs independently of schema changes

- **WHEN** starter data changes and the schema does not
- **THEN** developers receive the updated starter data on startup without a new EF migration

### Requirement: Seeding Can Be Turned Off

The AppHost MUST expose a `--Seed` input. It MUST default to enabled in Development and disabled otherwise. When seeding is disabled, `ResellerWorkflow` MUST NOT wait on `SeedWorkflow`. Test hosts MUST be able to start without the seeder.

#### Scenario: Seeding workflow is disabled

- **WHEN** the AppHost is started with `--Seed false` or an equivalent non-Development configuration
- **THEN** `SeedWorkflow` is not auto-started
- **AND** `ResellerWorkflow` has no dependency on `SeedWorkflow`, so application startup is unaffected

#### Scenario: Tests do not activate the seeder

- **WHEN** a capability test run starts the AppHost workflow fixture
- **THEN** `SeedWorkflow` is not started
- **AND** the tests remain responsible for their own datasets

### Requirement: App Configuration Is Shared

The AppHost MUST deliver `Agents`, `Quartz`, and `Seeding` through one App Configuration workflow that both `ResellerWorkflow` and `SeedWorkflow` can depend on, without starting API, UI, or the worker hub in order to seed configuration.

#### Scenario: Seeder and runtime read the same Seeding section

- **WHEN** the AppHost starts with a `Seeding` section in its configuration
- **THEN** that section is written to the App Configuration emulator before the seeder runs
- **AND** the seeder and the rest of the development environment observe the same `Seeding` keys

### Requirement: Manual Re-Run

When `SeedWorkflow` is registered, a developer MUST be able to run seeding again from the Aspire dashboard. The run MUST report completion, including inserted and skipped counts surfaced from the seeder logs. The dashboard re-run MUST NOT require `CapabilityCatalog` seed projects.

#### Scenario: Manual re-run

- **WHEN** the developer runs the seeding command against an already seeded database
- **THEN** seeding completes without duplicates or overwrites
- **AND** the command result or logs report inserted and skipped counts per level and entity

#### Scenario: Catalog seed role stays unused

- **WHEN** the environment starts or the developer re-runs seeding
- **THEN** `SeedWorkflow` runs the `dev-seeding` project directly
- **AND** `CapabilityCatalog.SeedReferences` is not required
