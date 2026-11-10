# ADR 0002: Modules are pulled by immutable release tag

- **Status:** Accepted (replaces the earlier "sibling checkout while local" decision)
- **Deciders:** Platform owner
- **Last reviewed:** 2026-11-10

## Context
The modules live in their own repository, `terraform-modules`, and are released as tags. The first version of this repository used a sibling folder so it could be tested before anything was published. That made the repository dependent on a particular folder layout on one machine.

## Considered options
1. **Sibling relative path.** Fast loop, but the repository does not stand alone.
2. **Pinned git tag (chosen).** Same as real use; every consumer sees the same code.
3. **Pinned commit hash.** Strongest against a rewritten tag, harder to read.
4. **Vendor a copy.** Drifts.

## Outcome
Every module source is `git::https://…/terraform-modules.git//modules/aws/<module>?ref=vX.Y.Z`. An upgrade is a pull request that changes the tag and shows the plan. Tag protection in the module repository keeps published tags immutable.

## Consequences
- ✅ The repository stands alone and behaves the same locally and in CI.
- ✅ Upgrades are explicit, reviewed and reversible.
- ⚠️ The module repository must be readable by CI. While it is private, CI needs a read-only token; once it is public, the token step is deleted.
- ⚠️ A policy that wants commit hashes (`CKV_TF_1`) is skipped on purpose; teams with stricter supply-chain needs can pin hashes with the tag in a comment.
- 🔁 Revisit when an automated bot can propose version bumps.
