# Workflow Actions: Capability Achievement Exchange

## Header

- **Capability**: capability-achievement-exchange
- **OpenSpecRef**: dev-workflow-actions-and-seeding#Running a cross-capability workflow
- **Description**: Atomic UI actions for viewing qualified listing achievements emitted by the search campaign lifecycle.
- **Plays Against**: `Amiasea.Reseller.AchievementExchange.Ui` (Blazor plug-in)

## Actions

### ViewQualifiedListings

**OpenSpecRef**: dev-workflow-actions-and-seeding#Running a cross-capability workflow

1. NavigateTo("Achievements")
2. ClickTab("Qualified Listings")
3. AssertTableContains("<campaign-name>", "<listing-id>")
4. ClickRow("<qualified-listing-id>")
5. AssertBanner("Achievement details loaded")

### VerifyAchievement

**OpenSpecRef**: dev-workflow-actions-and-seeding#Running a cross-capability workflow

1. ClickRow("<qualified-listing-id>")
2. ClickButton("Verify")
3. SelectDropdown("Condition Grade")
4. ClickButton("Confirm")
5. AssertBanner("Achievement verified")

## ARIA Contract

- All controls located by accessible role (`role="button"`), `<label>` text, or link text only
- No CSS/XPath selectors; no `data-testid`
- Waits are condition-based (poll for role/label to appear or become enabled)
