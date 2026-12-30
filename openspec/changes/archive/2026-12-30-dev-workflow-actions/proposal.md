# Proposal: Developer Workflow Actions

## Why

Seeding now automatically populates a fresh development environment with baseline reference data and optional sample activity, but developers still must manually click through the UI to advance listings through the sourcing-to-achievement lifecycle. A dedicated, ergonomic developer tool (not a test suite) is needed to drive user-facing workflows across capabilities through the real UI on demand — exercising campaigns, sourcing, qualification, and the achievement exchange — while strengthening UI accessibility/locator clarity for future automated testing.

## What Changes

- Adopt **Playwright MCP + Playwright Chrome Extension** as the workflow execution runtime, instead of a standalone .NET console CLI. The MCP server reads the live ARIA tree from your authenticated Chrome tab and drives role/label-based interactions directly in the browser.
- Define **Markdown workflow files** (capability atomic actions + end-to-end scenarios) that the AI assistant translates into Playwright MCP tool calls (`browser_snapshot`, `browser_click`, `browser_fill`, etc.) against the live Blazor UI.
- Place capability-level workflow files in `workbench/openspec/specs/<capability>/` alongside OpenSpec specs, listing atomic UI actions using ARIA roles and labels.
- Place end-to-end cross-capability scenarios (e.g. `FullSourcingToExchange`) in `workbench/workflows/` referencing atomic actions across `search-campaign` and `capability-achievement-exchange` in sequence.
- No test coupling — workflow actions are never executed by `dotnet test`.
- No custom Chrome extension, backend API MCP, or .NET console project to maintain — the Playwright Chrome extension you already installed is the bridge.

## Capabilities

### New Capabilities

- `dev-workflow-actions`: A developer ergonomic workflow system driven through Playwright MCP + Chrome Extension. Provides Markdown-defined, role/label-based workflow actions for configuring campaigns/sources, running sourcing, inspecting discovered listings, and observing qualified listing achievements — with 1:1 traceability to OpenSpec specs.

### Modified Capabilities

- None. This change references existing `search-campaign` and `capability-achievement-exchange` UI behavior but does not change their spec-level requirements.

## Impact

- New Markdown workflow files at `workbench/openspec/specs/search-campaign/`, `workbench/openspec/specs/capability-achievement-exchange/`, and `workbench/workflows/`.
- No changes to capability repos — actions drive their UIs externally via Playwright MCP.
- Future automated UI tests may reuse the same strengthened ARIA controls as a byproduct.
