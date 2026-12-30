# Scenario: FullSourcingToExchange

## Header

- **Description**: End-to-end cross-capability flow — create and enable a search campaign, assign a source, start sourcing, then view the qualified listing achievement.
- **Capabilities**: search-campaign → capability-achievement-exchange
- **OpenSpecRef**: dev-workflow-actions-and-seeding#Running a cross-capability workflow
- **Mode**: Headed (default) or headless; attach to existing running UI URL
- **Prereq**: Start the AppHost and trigger `reseller-workflow` per `workflows/dev-workflow-actions.md`, then connect Playwright MCP Chrome extension.

## Steps

1. **SearchCampaign.CreateSearchCampaign** — Panasonic Sample Campaign (navigate to Blazor UI URL from Aspire Dashboard "Blazor UI (Sourcing Entry)" row)
2. **SearchCampaign.EnableCampaign** — Panasonic Sample Campaign
3. **SearchCampaign.AddSourceAssignment** — Panasonic Sample Campaign → Craigslist
4. **SearchCampaign.StartSourcingRun** — Panasonic Sample Campaign
5. **CapabilityAchievementExchange.ViewQualifiedListings** — confirm Panasonic Sample Campaign appears
6. **CapabilityAchievementExchange.VerifyAchievement** — confirm grade assignment

## Expected Outcome

- Developer ends on the Achievement Exchange UI with a populated qualified listing for the Panasonic campaign
- All state changes are visible immediately in the live Blazor UI
- No `dotnet test` involvement; actions driven via Playwright MCP against the running UI
