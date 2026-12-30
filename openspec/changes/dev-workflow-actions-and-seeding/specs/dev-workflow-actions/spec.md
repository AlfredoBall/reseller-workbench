# Spec Delta: Developer Workflow Actions (`dev-workflow-actions`)

## Purpose

Defines user-visible behavior for a Playwright-based developer ergonomic tool that executes repeatable, cross-capability workflow actions through the real application UI to populate, advance, and inspect domain state.

Target: no repository yet. When implemented, the tool should live outside capability `test/` projects (planned path `dev-tools/workflow-actions`). The first actions drive `capabilities/search-campaign` and `capabilities/capability-achievement-exchange`. This work starts after `dev-seeding` and `aspire-capability-architect` seeding tasks are done.

## ADDED Requirements

### Requirement: Named, Composable Workflow Actions
The tool MUST expose discrete, named workflow actions aligned with user-visible capabilities and OpenSpec scenarios so developers can populate or advance the system either one action at a time or by composing multi-step workflows.

#### Scenario: Running a single capability action
- **WHEN** a developer runs a single named workflow action (for example, creating a search campaign with targets and source assignment)
- **THEN** the action interacts with the live UI to perform the workflow
- **AND** the resulting state is visible immediately in the application UI

#### Scenario: Running a cross-capability workflow
- **WHEN** a developer runs a composed end-to-end workflow (for example, creating/activating a campaign, starting a sourcing run, waiting for processing, and viewing emitted achievement events)
- **THEN** actions execute sequentially across the participating capabilities' UI routes
- **AND** the developer ends up on a populated UI reflecting the real cross-capability flow

### Requirement: Ergonomic Developer Execution Modes
The tool MUST be optimized for local developer ergonomics, supporting both visible (headed) and fast (headless) execution against a running UI endpoint.

#### Scenario: Headed visual inspection
- **WHEN** a developer runs a workflow action in headed mode
- **THEN** the browser window is visible so the developer can observe interactions, inspect resulting pages, and debug UI flows directly

#### Scenario: Headless rapid population
- **WHEN** a developer runs a workflow action or composed scenario in headless mode
- **THEN** the workflow completes without opening a visible browser window and prints a clear summary of actions executed and key resulting URLs or IDs

#### Scenario: Targeting an existing running environment
- **WHEN** a developer supplies the running UI URL
- **THEN** the tool attaches directly to that instance without forcing a full infrastructure restart

### Requirement: Resilient Interaction via Accessible UI Controls
Workflow actions MUST drive the application strictly through user-visible semantics (headings, roles, labels, and links) rather than brittle internal DOM selectors or test-only attributes.

#### Scenario: UI interaction matches human usage
- **WHEN** a workflow action navigates between capabilities, fills forms, applies filters, or submits mutations
- **THEN** it locates controls by accessible role, label, or link text
- **AND** it gracefully waits for asynchronous page loads and background processing to settle without fragile fixed sleeps

#### Scenario: Missing or ambiguous controls fail diagnostically
- **WHEN** a UI page lacks an expected accessible label, heading, or control
- **THEN** the action fails with a clear diagnostic pointing to the workflow step and missing user-visible control, highlighting where UI accessibility should be strengthened

### Requirement: OpenSpec Alignment & Test Independence
Workflow actions MUST complement OpenSpec definitions without masquerading as an automated test suite.

#### Scenario: Clear traceability to OpenSpec
- **WHEN** a developer browses available workflow actions
- **THEN** each action clearly indicates which capability and user-visible workflow/scenario it exercises

#### Scenario: Clean separation from testing
- **WHEN** a developer runs the standard test suite
- **THEN** workflow actions do not run automatically as tests
- **AND** future automated UI tests can adopt the same strengthened UI controls and action building blocks when needed
