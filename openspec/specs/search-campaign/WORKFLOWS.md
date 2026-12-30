# Workflow Actions: Search Campaign

## Header

- **Capability**: search-campaign
- **OpenSpecRef**: dev-workflow-actions-and-seeding#Running a single capability action
- **Description**: Atomic UI actions for configuring search campaigns, targets, and source assignments in the Blazor UI.
- **Plays Against**: `Amiasea.Reseller.SearchCampaign.Ui` (Blazor plug-in)

## Actions

### CreateSearchCampaign

**OpenSpecRef**: dev-workflow-actions-and-seeding#Running a single capability action

1. Read the Blazor UI HTTPS endpoint URL from Aspire (`blazor-ui` resource row — `Blazor UI (Sourcing Entry)`) or use the open Chrome tab; NavigateTo("<blazor-ui-url>")
2. ClickLink("Search Campaigns") (or equivalent campaign list navigation)
3. ClickButton("Create Campaign")
3. FillTextbox("Campaign Name")
4. FillTextbox("Fuzzy Query")
5. FillDecimal("Minimum Target Margin")
6. ClickButton("Save")
7. AssertBanner("Campaign created")

### EnableCampaign

**OpenSpecRef**: dev-workflow-actions-and-seeding#Running a single capability action

1. ClickRow("<campaign-name>")
2. ClickButton("Enable")
3. AssertBanner("Campaign enabled")

### AddSourceAssignment

**OpenSpecRef**: dev-workflow-actions-and-seeding#Running a single capability action

1. ClickRow("<campaign-name>")
2. ClickButton("Add Source")
3. SelectDropdown("Source Provider")
4. ClickButton("Assign")
5. AssertBanner("Source assigned")

### StartSourcingRun

**OpenSpecRef**: dev-workflow-actions-and-seeding#Running a cross-capability workflow

1. ClickRow("<campaign-name>")
2. ClickButton("Start Sourcing")
3. AssertBanner("Sourcing started")

## ARIA Contract

- All controls located by accessible role (`role="button"`), `<label>` text, or link text only
- No CSS/XPath selectors; no `data-testid`
- Waits are condition-based (poll for role/label to appear or become enabled)
