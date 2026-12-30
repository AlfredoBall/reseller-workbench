# Repository catalog

A repo root is a directory containing `.git` (as a directory or a gitfile); resolve it with `git rev-parse --show-toplevel`. Paths are relative to each group's base. Folders in `reseller-solution-workbench.code-workspace` are editor views, not the catalog: an entry may be a repo or may contain repos.

Containers, not repos: `reseller`, `amiasea-enterprise-solution-primitives`.

Ignore `amiasea-enterprise-solution-primitives\aspire-solution-architect`: it has no `.git` in this checkout.

## `C:\repos\alfredoball-reseller\workbench\`

| Repo | What it is | Guide |
| --- | --- | --- |
| `workbench` (repo root) | Assistant context for the whole workspace: this catalog, `AGENTS.md`, `openspec/`, and `workflows/`. No application code. | `AGENTS.md` |

## `C:\repos\alfredoball-reseller\reseller\`

| Repo | What it is | Guide |
| --- | --- | --- |
| `aspire-capability-architect` | Aspire AppHost: ResellerWorkflow, DataWorkflow, SchemaGenWorkflow, litellm/mock-llm. | `src\AGENTS.md`, `lite-llm\AGENTS.md` |
| `aspire-solution-architect` | Solution-level architect assets only; not the running AppHost. | — |
| `capabilities\search-campaign` | Discovery, itemization, valuation, qualification. | `AGENTS.md` |
| `capabilities\capability-achievement-exchange` | Cross-capability achievement ledger and events. | `AGENTS.md` |
| `capabilities\aquisition` | Acquisition playbooks and approval. Spelling has no `c`. | `AGENTS.md` |
| `capabilities\common` | Shared libraries; not a capability and not in the capability catalog. | `AGENTS.md` |
| `dev-seeding` | Seeder project stub; not a capability. OpenSpec id `dev-seeding`. | — |

## `C:\repos\amiasea-enterprise\`

| Repo | What it is | Guide |
| --- | --- | --- |
| `amiasea-enterprise` (repo root) | Separate enterprise repo. Leave alone unless the task names it. | `README.md` |

## `C:\repos\amiasea-enterprise-solution-primitives\`

| Repo | What it is | Guide |
| --- | --- | --- |
| `aspire-workflow-contract` | NuGet package: WorkflowEngine, WorkflowResource, CapabilityCatalog. | `AGENTS.md` |
| `aspire-workflow` | Base Aspire workflow implementations. | — |
| `netcore-host-worker-hub` | Worker hub image `ghcr.io/amiasea/netcore-host-worker-hub`. | — |
| `aspnetcore-host-api-pipeline` | API host image `ghcr.io/amiasea/aspnetcore-host-api`. | — |
| `blazor-host-ui-pipeline` | UI host image `ghcr.io/amiasea/blazor-host-ui-pipeline` plus source generator. | — |
| `blazor-contract-ui` | NuGet package: `IUiModule` contract. | — |
| `aspnetcore-graphql-schema-gen` | GraphQL schema generation image. | — |
| `ef-migrations` | Migrations image; builds and runs EF bundles. | — |
| `ef-migrations-design` | Design-time migration helpers. | — |
| `aspire-capability-architect` | Primitive capability architect reference; the reseller workspace has its own copy and does not run it. | — |

## Notes

- `aspire-capability-architect` (reseller) is the running AppHost; `aspire-solution-architect` (reseller) is assets only.
- `capabilities\common` and `dev-seeding` are not capabilities.
- Capability ids match folder names under `capabilities\`, except `common` and `dev-seeding`.
- Maintenance: add a row when a repo root is added. The `.git` rule is authoritative over any folder list.