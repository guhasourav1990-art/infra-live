# ADR 0002: Module sources are a sibling checkout while local, pinned tags once published

- **Status:** Accepted
- **Deciders:** Platform owner
- **Last reviewed:** 2026-11-05

## Context
The modules live in their own repository (`terraform-modules`). During local development, both repositories sit next to each other and must be testable without publishing anything.

## Considered options
1. **Pinned git tag from day one.** Correct for production, but cannot be used before the first push and slows the edit-test loop.
2. **Sibling relative path (chosen for now).** Fast loop; works offline.
3. **Vendor a copy of the modules.** Duplicates code; drift.

## Outcome
The stack uses `../../../terraform-modules/modules/aws/<module>`. Before any real apply, each source is switched to a pinned release tag (`?ref=vX.Y.Z`), and CI refuses an unpinned source. Continuous integration clones the modules repository next to this one.

## Consequences
- ✅ Edit a module and re-run the stack tests in seconds.
- ⚠️ This repository does not stand alone until the sources are pinned. Tracked as a target, not hidden.
