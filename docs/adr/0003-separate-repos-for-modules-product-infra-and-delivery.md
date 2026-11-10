# ADR 0003: Three repositories: module library, product infrastructure, delivery

- **Status:** Accepted
- **Deciders:** Platform owner
- **Last reviewed:** 2026-11-05

## Context
Three kinds of change have different owners, review needs and risk: building reusable modules, using them for a product's environments, and releasing application versions.

## Considered options
1. **One repository for everything.** Simple, but a module change, an environment change and an app release share one history and one permission set.
2. **Product infrastructure as a folder inside the module library.** Fewer repositories, but consumers could edit the library they depend on, and releasing a module tag would also release product changes.
3. **Separate repositories (chosen).** `terraform-modules` (library), `infra-live` (product infrastructure), `gitops-apps` (delivery).

## Outcome
Product teams change only `infra-live` and `gitops-apps`. The library changes through its own reviewed, tagged releases, and products adopt a new version by changing a pinned tag.

## Consequences
- Library and product changes are reviewed and released independently.
- Application releases never need infrastructure permissions.
- More repositories to keep consistent; the READMEs cross-link, and CI in each repo runs the same style of checks.
