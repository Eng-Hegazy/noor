# NOOR

A free, global, offline-first Islamic app. No ads, no subscriptions, no
paywalls, no forced registration, no AI.

## Status: Phase 1, milestone 1 (scaffolding + architecture + database)

This is the first implementation milestone. **It has not been run,
compiled, analyzed, or tested** — it was written in an environment with
no Flutter/Dart SDK and no network access, so `flutter pub get`,
`flutter analyze`, `flutter gen-l10n`, and `flutter test` have never
been executed against this code. See `IMPLEMENTATION_STATUS.md` for the
exact, honest breakdown of what that means per file.

## Getting started (run these yourself and report back what happens)

**This project has no `android/` or `ios/` platform folders yet** — it
was hand-written without `flutter create`, so those platform-specific
folders were never generated. `flutter pub get`, `flutter analyze`, and
`flutter test` (non-integration) should all work without them since
they operate at the Dart/package level, but `flutter build apk` and
`flutter run` will fail until they exist. Run this first:

```bash
flutter create . --project-name noor --org <your.reverse.domain>   # generates android/, ios/, etc. IN PLACE — does not touch existing lib/, pubspec.yaml, or test/
```

Then:

```bash
flutter pub get
flutter gen-l10n            # generates lib/core/localization/generated/app_localizations.dart
dart run build_runner build --delete-conflicting-outputs   # generates *.g.dart for Drift
flutter analyze
flutter test
flutter build apk --debug
```

Expect the first `flutter analyze`/`flutter test` run on freshly
hand-written code to surface real issues — that's normal, and exactly
why those commands haven't been claimed to pass here.

## What's implemented in this milestone

- Project scaffolding: `pubspec.yaml`, lint config, `.gitignore`, l10n config
- Core architecture skeleton (`lib/app`, `lib/core`, `lib/features/*`,
  `lib/data`, `lib/domain`, `lib/services`) per the approved plan
- Drift database schema: content provenance tables, Qur'an structural
  tables, user-data tables, with a non-destructive migration strategy
- Domain entities and abstract content-provider interfaces
- One concrete repository (`DatabaseQuranRepository`) wired against the
  schema — translation lookup intentionally throws `UnimplementedError`
  rather than returning fabricated data, since the translation-import
  step hasn't run yet
- `go_router` navigation shell: onboarding → home → Qur'an / Prayer /
  Adhkar / More, with every not-yet-built feature showing
  `DevelopmentPlaceholderScreen` instead of placeholder religious content
- English + Arabic ARB files (UI strings only — no religious content)
- A starting theme (light/dark, teal/gold palette)
- A content-import pipeline skeleton under `tool/content_import/`,
  deliberately separate from the app, with pipeline stages defined but
  no source-specific importer implemented yet
- Three real tests: database schema creation, a foreign-key rejection
  test, and RTL/LTR direction resolution — none of them has been
  executed

## What's deliberately NOT in this milestone

- Supabase/backend wiring — not added, since no V1 core feature needs it
- `.env.example` — not created, since no environment variable is
  actually required yet
- Any actual Qur'an/Hadith/Adhkar content — the database schema exists;
  no rows have been imported, since the content pipeline's
  source-specific importers aren't built yet
- Prayer/Qibla feature logic, audio playback, notifications — service
  interfaces are stubbed, implementations are the next milestone
- A full design system (only base theming exists so far)

## Content licensing

See `docs/content-licensing.md` for the approved source list and the
constraints each source carries (Tanzil for Arabic text, QuranEnc for
translations, a small verified Hadith subset pending Sunnah.com's
written permission for the full corpus, King Fahd Complex for audio).
Nothing in the content pipeline is permitted to bundle a source that
isn't listed there.
