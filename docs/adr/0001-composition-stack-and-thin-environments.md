# ADR 0001: One composition stack, thin environment folders

- **Status:** Accepted
- **Deciders:** Platform owner
- **Last reviewed:** 2026-11-05

## Context
Dev, stage and prod must have the same shape so that promotion has no surprises. Copying module calls into three folders lets them drift.

## Considered options
1. **Copy module calls into each environment.** Simple, but structure drifts silently.
2. **Workspaces on one root.** One code path, but a single state bucket and a high risk of applying to the wrong environment.
3. **One composition stack called by thin environment folders (chosen).** The stack holds the wiring; each environment holds only inputs.

## Outcome
`stacks/platform` wires the hub cluster, the environment registry, secret containers and the CI identity. `envs/<name>` call it with their own sizes and pipeline subject. Production differs only by inputs: a larger node pool and a CI identity limited to the protected prod environment.

## Consequences
- A structural change is made once and reaches every environment through the normal promotion order.
- Each environment has its own state and its own credentials; there is no shared root.
- Environment folders are small enough to review at a glance.
