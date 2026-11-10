# ADR 0003: Repository topology for a platform run as a product

- **Status:** Accepted (replaces "three repositories")
- **Deciders:** Platform owner
- **Last reviewed:** 2026-11-10

## Context
The platform is a product with internal customers. Different kinds of change have different owners, review needs and risk, and customers must be able to adopt it by copying a small, clear example.

## Considered options
1. **One repository for everything.** One history and one permission set for unrelated changes.
2. **Product infrastructure inside the platform repositories.** Customers edit what they depend on.
3. **Separate repositories by change cadence and owner (chosen).**

## Outcome

| Repository | Owner | Changes |
|---|---|---|
| `aws-landing-zone` | platform security | rarely: accounts, guardrails, shared network, state buckets |
| `terraform-modules` | platform | weekly, as tagged releases |
| `infra-live` (this one) | platform | the platform's own stacks: hub cluster, registry |
| `argocd-platform` | platform | the hub ArgoCD and add-ons |
| `platform-workflows` | platform | rarely: shared pipelines |
| `gitops-apps` | product teams | many times a day: what runs |
| `example-product` | platform, copied by teams | the pattern customers follow |
| `platform-architecture` | platform | the reasoning, standards, stories |

## Consequences
- ✅ A module release, an account change and an application deploy never share a history or a permission set.
- ✅ Customers copy one small repository, not the platform.
- ⚠️ More repositories to keep consistent; READMEs cross-link, and every repository runs the same style of check script.
