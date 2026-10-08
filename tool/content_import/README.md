# NOOR content-import pipeline

This is a **separate Dart command-line tool**, not part of the shipped
app — nothing here is compiled into the Flutter binary. It exists to
turn the sources approved in the content-licensing audit into verified,
provenance-tagged rows for the local database.

## Status

Skeleton only in this milestone. The pipeline stages below are defined
as interfaces/structure; the actual fetch-and-validate logic for each
source (Tanzil, QuranEnc, the verified Hadith subset) is the next
content-pipeline milestone, not part of this scaffolding pass.

## Pipeline stages (per the approved plan)

1. Fetch/import source content
2. Validate structure
3. Validate required metadata
4. Validate licensing metadata
5. Validate references
6. Reject missing provenance
7. Reject duplicate content
8. Generate deterministic IDs
9. Produce importable SQLite data
10. Produce a content manifest/version report

## Why this stays separate from `lib/`

The app must never make a live call to Tanzil/QuranEnc/Sunnah.com at
runtime — those sources are only touched here, by us, under manual
compliance review each time the pipeline runs. The app only ever reads
the resulting local `noor.sqlite` file that this tool produces.
