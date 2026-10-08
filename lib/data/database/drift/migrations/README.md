# Migration policy

- Every schema change bumps `NoorDatabase.schemaVersion` and adds a step
  inside `onUpgrade` in `noor_database.dart`.
- Migrations must be **additive**: new tables, new nullable columns, or
  new columns with a safe default. This matches the "no destructive
  migrations" rule from the approved plan.
- If a column genuinely needs to be removed or renamed, do it in two
  releases: (1) stop writing to it and add the replacement, (2) drop it
  only after a release cycle has passed, so a user who hasn't updated
  yet never hits a broken migration.
- Religious-content rows are never migrated by editing `arabicText` in
  place. A text correction is a new `contentVersion` on a
  `ReligiousContentItems` row (or, if the identity of the content
  changes, a new `contentId`), imported by the content pipeline — not a
  hand migration.

## Pre-production Baseline

During early scaffolding and development (Phase 1, milestone 1), `schemaVersion`
remains 1 as the initial baseline. All initial structural constraints (e.g.
unique keys on `quran_ayahs` and `downloaded_audio`) are configured directly
in the v1 schema before any production release or data deployment occurs.
Migration steps in `onUpgrade` begin with `schemaVersion` 2 upon the first
post-release schema update.

