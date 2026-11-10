# infra-live

The **platform-owned live infrastructure**: what the platform team runs in the **platform account of each environment** (dev, stage, prod), on top of the accounts and shared network that [`aws-landing-zone`](https://github.com/guhasourav1990-art/aws-landing-zone) provides.

> Product teams do **not** put their infrastructure here. They use [`example-product`](https://github.com/guhasourav1990-art/example-product) as the pattern. Original and generic; placeholder accounts and names only.

## What this repository runs, per environment

```mermaid
flowchart LR
    subgraph PLAT["Platform account (one per environment)"]
      VPC["Shared VPC<br/>(from the landing zone)"]
      STATE[("Terraform state bucket<br/>(from the landing zone)")]
      HUB["Platform EKS cluster<br/>hosts the hub ArgoCD"]
      REG[("Container registry<br/>one repository per product service")]
      SEC["Secret containers · CI identity"]
    end
    subgraph PRODS["Product accounts, same environment"]
      PC1["Product cluster A"]
      PC2["Product cluster B"]
    end
    VPC -. "subnets" .-> HUB
    HUB -- "manages" --> PC1
    HUB -- "manages" --> PC2
    PC1 -- "pulls images" --> REG
    PC2 -- "pulls images" --> REG
```

| Owned here | Not owned here |
|---|---|
| Platform EKS cluster per environment (the hub) | Accounts, shared VPC, state buckets: [`aws-landing-zone`](https://github.com/guhasourav1990-art/aws-landing-zone) |
| Container registry per environment, one repository per `<product>/<service>` | Product clusters, databases, queues: each product's own repository |
| Platform secret containers, CI identity | What runs in the clusters: [`gitops-apps`](https://github.com/guhasourav1990-art/gitops-apps) |
| | ArgoCD installation and add-ons: [`argocd-platform`](https://github.com/guhasourav1990-art/argocd-platform) |

## How it uses the central library

Every module is pulled from [`terraform-modules`](https://github.com/guhasourav1990-art/terraform-modules) **by release tag** (`?ref=v0.2.0`). There is no copy of module code here.

## Layout

```
stacks/platform/       the wiring: hub cluster + registry + secrets + CI identity
envs/dev|stage|prod/   thin: backend, provider role, inputs. Structure never differs.
docs/adr/              decisions
scripts/check.sh       fmt, validate, tests with a mocked cloud, security scan
```

## Products request their registry repositories here

1. Add the product to `image_repositories` in `envs/dev`, `envs/stage` and `envs/prod`:
   ```hcl
   image_repositories = {
     orders  = ["api", "worker"]
     billing = ["api"]
   }
   ```
2. Open a pull request. The platform team reviews it. Merge creates `orders/api`, `orders/worker` and `billing/api` in each environment's registry, with immutable tags and scan on push.

The same repository name exists in every environment, so promotion copies an image by name from the dev registry to stage, then prod.

## Verified status

| Claim | Evidence | State |
|---|---|---|
| Stack and all three environments validate, modules fetched by tag | `scripts/check.sh` | ✅ run locally |
| Behaviour tests (registry per product, secrets, input validation) with a mocked cloud | `terraform test`, 4 tests | ✅ run locally |
| Security scan clean (one documented skip: tags instead of commit hashes) | checkov | ✅ run locally |
| CI green on GitHub | none | 🎯 not yet run (needs `MODULES_READ_TOKEN` while the module repo is private) |
| Applied to a real AWS account | none | 🎯 not done, not claimed |

## Known gaps (on purpose, visible)

- **Placeholder subnet ids and accounts.** Real values come from the landing-zone outputs.
- **The hub ArgoCD is not installed here.** This repository creates the cluster; installation lives in [`argocd-platform`](https://github.com/guhasourav1990-art/argocd-platform).
- **Node groups, add-on IAM roles and cluster access entries** use the module defaults; production would tune them.
