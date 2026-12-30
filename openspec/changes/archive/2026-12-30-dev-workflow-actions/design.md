# Design: Developer Workflow Actions

## Runtime: Playwright MCP + Chrome Extension

The tool runtime is the Playwright MCP server (`@playwright/mcp@latest --extension`) paired with the Playwright Chrome extension already installed. The MCP server reads structured accessibility-tree snapshots (`browser_snapshot`) from the live, authenticated Chrome tab and executes clicks/fills against ARIA roles and labels via `browser_click`, `browser_fill`, etc. No custom Chrome extension, no .NET console project, no backend API MCP.

## Workflow File Layout

All workflow artifacts live in `workbench/`, never inside capability repos:

```
workbench/
├── openspec/
│   └── specs/
│       ├── search-campaign/
│       │   └── WORKFLOWS.md          # Atomic UI actions for search-campaign plug-in
│       └── capability-achievement-exchange/
│           └── WORKFLOWS.md          # Atomic UI actions for achievement-exchange plug-in
└── workflows/
    └── full-sourcing-to-exchange.md  # Cross-capability chained scenario
```

## Capability-Level Workflow Files (`openspec/specs/<capability>/WORKFLOWS.md`)

Each file lists atomic, reusable UI actions for one capability's plug-in. Actions are written as imperative, ARIA-first steps:

```
## Workflow Actions: Search Campaign

### CreateSearchCampaign
OpenApp -> NavigateTo("Campaigns") -> ClickButton("Create Campaign") ->
FillTextbox("Campaign Name") -> FillTextbox("Fuzzy Query") ->
FillDecimal("Minimum Target Margin") -> ClickButton("Save") ->
AssertBanner("Campaign created")

### EnableCampaign
ClickRow("Panasonic Sample Campaign") -> ClickButton("Enable")

### AddSourceAssignment
ClickRow("<campaign>") -> ClickButton("Add Source") ->
SelectDropdown("Craigslist") -> ClickButton("Assign")
```

Each action:
- Declares `Name`, `Capability`, `OpenSpecRef`, and `Description` (as a front-matter comment block)
- Uses only `ClickButton`, `FillTextbox`, `SelectDropdown`, `ClickRow`, `NavigateTo`, `AssertBanner` primitives mapped to ARIA roles (`role="button"`, `<label>`, link text)
- Never uses CSS/XPath selectors or `data-testid`

## End-to-End Scenario Files (`workbench/workflows/`)

Chained scenarios reference atomic actions across capabilities:

```
## Scenario: FullSourcingToExchange
1. SearchCampaign.CreateSearchCampaign (Panasonic Sample Campaign)
2. SearchCampaign.EnableCampaign
3. SearchCampaign.AddSourceAssignment
4. SearchCampaign.StartSourcingRun
5. AchievementExchange.ViewQualifiedListings
```

The AI assistant resolves each step to its atomic Playwright MCP calls against the live Blazor UI.

## ARIA & Accessibility Contract

- Actions locate controls by accessible role, `<label>`, or link text only
- If a control lacks a usable accessible label/role, the action fails with a diagnostic naming the step and missing control — the fix is an ARIA markup change in the capability's UI plug-in (not in workflow files)
- Waits are condition-based (poll for role/label to appear or become enabled), never fixed `Task.Delay` sleeps

## OpenSpec Traceability

Every action references an OpenSpec scenario id via `OpenSpecRef`. Workflow files are not specs themselves; they are developer-facing execution aids that point at spec-level behavior. No workflow behavior is user-visible outside the tool, so no delta spec changes are required for actions themselves.

## Test Independence

- Workflow actions are never executed by `dotnet test`
- Capability test projects continue to control their own data and do not invoke workflow files
- Future automated UI tests may reuse the same ARIA controls as a byproduct, but that is optional and out of scope for this change

## Follow-Up (Not in This Change)

- A CLI wrapper around Playwright MCP for non-AI invocation (deterministic YAML replay) is out of scope
- Backend API MCP is out of scope (bypasses UI state transitions and ARIA validation)
- Reset & Seed wipe scope remains deferred (see `dev-workflow-actions-and-seeding`)
