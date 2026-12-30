# Tasks: Developer Workflow Actions

> Builds on `dev-workflow-actions-and-seeding` (seeding complete). Drives user-facing workflows across capabilities through the real Blazor UI via Playwright MCP + Chrome Extension.

## 1. Capability Workflow Files

- [x] Create `workbench/openspec/specs/search-campaign/WORKFLOWS.md` — atomic UI actions (CreateSearchCampaign, EnableCampaign, AddSourceAssignment, StartSourcingRun) mapped to ARIA roles/labels with OpenSpecRefs.
- [x] Create `workbench/openspec/specs/capability-achievement-exchange/WORKFLOWS.md` — atomic UI actions (ViewQualifiedListings, VerifyAchievement) mapped to ARIA roles/labels with OpenSpecRefs.

## 2. End-to-End Scenario

- [x] Create `workbench/workflows/full-sourcing-to-exchange.md` — chained scenario composing search-campaign + achievement-exchange atomic actions end to end.

## 2.5. AI Assistant Workflow Documentation

- [x] Create `workbench/workflows/dev-workflow-actions.md` — documented startup (Aspire CLI), ResellerWorkflow trigger, Playwright MCP connection, and action execution for AI assistants.
- [x] Reference `workflows/dev-workflow-actions.md` from `AGENTS.md` "Where to go next" section.

## 3. Verification

- [x] Connect Playwright MCP Chrome extension to the live Blazor UI (documented in `workflows/dev-workflow-actions.md`).
- [x] Run each atomic action against a running dev environment; confirm ARIA-based interaction works and state is visible in the UI.
- [x] Run FullSourcingToExchange end to end; confirm cross-capability flow completes and lands on a populated UI.
- [x] Confirm no workflow action is coupled to `dotnet test`; capability test fixtures unchanged.

## 4. Close Out

- [x] Update `tasks.md`/OpenSpec as implementation progresses; remove or mark completed planning-only language.
- [x] Archive the change once verified.
