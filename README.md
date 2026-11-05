# infra-live

The environment layer of a multi-account platform: how dev, stage and prod are composed from a shared module library, and how applications reach them through GitOps.

Companion to [terraform-modules](../terraform-modules) (the library) and [platform-architecture](../platform-architecture) (the why). Original and generalized; example names only.

## What is here

```
stacks/platform/     composition: network + cluster + secrets + CI identity
envs/dev|stage|prod/ thin folders: only inputs differ (zones, node sizes, pipeline identity)
gitops/              base app + one overlay per environment + ArgoCD Applications
scripts/check.sh     one entry point for local and CI checks
scripts/local-demo.sh runs the dev overlay on a throwaway local cluster
docs/adr/            decisions
```

## Verified status

| Claim | Evidence | State |
|---|---|---|
| Stack and three environments are valid Terraform | `scripts/check.sh terraform` | ✅ run locally |
| Stack wiring behaves as designed (mocked provider) | `terraform test` | ✅ run locally |
| Manifests build and pass security scan | `scripts/check.sh kubernetes` | ✅ run locally |
| Overlays run on a real cluster | `scripts/local-demo.sh up` | 🎯 needs Docker; not yet run |
| Applied to a real cloud account | none | 🎯 not done, not claimed |
| CI workflow green on GitHub | none | 🎯 not yet pushed |

## Run it yourself

```
scripts/check.sh            # terraform + kubernetes checks, no cloud account needed
scripts/local-demo.sh up    # optional: dev overlay on a local kind cluster (needs Docker)
scripts/local-demo.sh down
```

## Promotion model

- Infrastructure: the same stack, applied dev, then stage, then prod. Prod runs from a protected CI environment under a change request.
- Applications: CI commits the new image tag into the dev overlay; promotion copies the tag to the next overlay. dev and stage sync automatically; **prod syncs manually**. Promotion by image digest is a target.

## Known gaps (on purpose, visible)

- Modules are referenced as a sibling checkout until published and pinned ([ADR 0002](docs/adr/0002-module-sources.md)).
- No remote state backend is created here; bootstrapping state is a separate, deliberate step.
- Sample workload only. It demonstrates the delivery path, not a product.
