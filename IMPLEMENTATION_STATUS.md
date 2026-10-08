# Implementation status — honest, per-file

## Verified locally in Flutter 3.47.5 / Dart 3.13.4 environment

All commands executed directly against the local environment:
- `flutter analyze --no-pub` ➔ **PASSED** (0 issues found)
- `flutter test --no-pub` ➔ **PASSED** (48 / 48 tests passed across 8 test suites)
- `flutter build bundle` ➔ **PASSED** (packaged assets survive Flutter build, verified in `build/flutter_assets/assets/database/`)
- `dart run build_runner build` ➔ **PASSED** (clean codegen, 112 outputs written)
- `flutter gen-l10n` ➔ **PASSED** (English and Arabic localization classes generated)
- `dart run tool/content_import/bin/import.dart` ➔ **PASSED** (deterministic Tanzil Quran import pipeline verified)

---

## Content DB packaging & first-launch installation verified

1. **Packaged Flutter assets**:
   - `assets/database/noor.sqlite` (2,510,848 bytes, SHA256: `f984228cdafe3311b60d9ef26b1f5eb0c45d131d269ee74afa5aab3a6efa8368`)
   - `assets/database/manifest.json` (metadata manifest)
   - Configured in `pubspec.yaml` under `flutter.assets`.
   - Verified via `flutter build bundle` output in `build/flutter_assets/assets/database/noor.sqlite`.
2. **First-launch installation service**:
   - Implemented in `lib/data/database/database_installer.dart`.
   - Integrated into `lib/data/database/drift/connection/connection.dart` within `LazyDatabase`.
   - **Scenario A (Fresh install)**: Copies bundled asset to writable app documents directory via atomic staging file (`.tmp`), validates SQLite header and SHA-256 checksum, then atomically renames.
   - **Scenario B (Second launch)**: Detects existing database and leaves it untouched (idempotent).
   - **Scenario C (User data protection)**: Preserves existing user bookmarks, progress, and settings without overwriting.
   - **Scenario D (Fail-closed)**: Corrupted assets (bad header, checksum mismatch) fail closed, cleaning up temporary files and never producing a corrupted database. Interrupted 0-byte files are detected and repaired.
3. **Drift compatibility & offline guarantee**:
   - Installed database opens cleanly through `NoorDatabase` at `schemaVersion: 1`.
   - All 11 tables present, `PRAGMA integrity_check` passes, `PRAGMA foreign_key_check` passes.
   - `DatabaseQuranRepository` operates 100% offline with zero network, HTTP, or Dio calls.
   - Verified: 114 Surahs, 6,236 Ayahs, all 30 Juzs, all 604 Madinah Mushaf pages, spot checks (1:1, 1:7, 2:1, 2:255, 114:6), and Tanzil provenance.

---

## Tanzil Arabic Quran content import pipeline implemented

The deterministic, fail-closed Tanzil import pipeline is implemented in `tool/content_import/src/tanzil/`:
1. **Canonical source files and checksums**:
   - `tool/content_import/data/quran-uthmani.txt` (SHA256: `bf4f57b968d03f4131c070b1e285da9be0e0a108a21c910e872801ca273312c8`, 6,236 ayahs)
   - `tool/content_import/data/quran-data.xml` (SHA256: `8867c1d88191472adec9db694b3cd9f135b1a2ef580574d32cf888dcb22c5c7a`, 114 surahs, 30 juzs, 604 pages)
   - Matches CC BY 3.0 license and attribution documented in `docs/content-licensing.md`.
2. **Pipeline architecture**:
   - `tanzil_models.dart`: Immutable models for surahs, ayahs, boundary ranges, source provenance, and results.
   - `tanzil_parser.dart`: Pure parsing of metadata XML and Uthmani text (`txt-2` format), resolving juz and page numbers per ayah.
   - `tanzil_validator.dart`: Fail-closed validator checking 114 surahs, 6,236 ayahs, strict sequential ordering, non-empty text, bounds, and deterministic identifiers (`quran:s:a`).
   - `tanzil_verifier.dart`: Post-generation SQLite verifier checking `PRAGMA integrity_check`, `PRAGMA foreign_key_check`, orphan absence, duplicate checks, and religious spot-checks (1:1, 1:7, 2:1, 2:255, 114:6).
   - `tanzil_importer.dart`: Atomic writer generating SQLite database (`.tmp` promotion pattern) inside a single transaction with exact DDL matching Drift schema version 1.
   - `manifest.json`: Emits metadata manifest with content hashes and verification details.
   - `tool/content_import/bin/import.dart`: Standalone CLI tool.
3. **Comprehensive automated tests**:
   - `test/tool/content_import/tanzil_import_test.dart` (14 tests) verifying parser, validator error rejections, determinism, fail-closed abort without partial files, SQLite integrity, and end-to-end reading through `DatabaseQuranRepository`.

---

## Discrepancies addressed and verified

Four discrepancies identified between the previous handoff notes and the actual codebase have now been resolved and verified with dedicated test coverage:

1. **Quran Ayah uniqueness constraint**:
   - `QuranAyahs` table (`lib/data/database/drift/tables/quran_tables.dart`) now defines `uniqueKeys => [{surahNumber, ayahNumberInSurah}]`.
   - Verified via test in `test/data/database/noor_database_test.dart` that duplicate ayah positions cannot be inserted.
2. **Downloaded audio uniqueness constraint**:
   - `DownloadedAudio` table (`lib/data/database/drift/tables/user_data_tables.dart`) now defines `uniqueKeys => [{reciterId, surahNumber}]`.
   - Verified via test in `test/data/database/noor_database_test.dart` that duplicate downloads for the same reciter and surah are rejected.
3. **Router error handling & errorBuilder**:
   - Added `AppErrorScreen` (`lib/core/routing/app_error_screen.dart`) adhering to NOOR's Material 3 visual language (Scaffold, AppBar, theme colors, Icon, centered text).
   - Wired `errorBuilder: (context, state) => AppErrorScreen(error: state.error)` in `lib/core/routing/app_router.dart`.
   - Added localized UI strings (`errorPageTitle`, `errorPageMessage`, `errorReturnHome`) in `app_en.arb` and `app_ar.arb`.
   - Verified via widget tests in `test/core/routing/app_router_test.dart`: valid routes work, invalid routes show localized error screen, and return-to-home button navigates safely without route loops.
4. **Quran content provenance resolution**:
   - `DatabaseQuranRepository` (`lib/data/repositories/quran_repository.dart`) now inner-joins `ContentSources` with `ReligiousContentItems` and `QuranAyahs`.
   - `_rowToAyah` maps `ContentProvenance` directly from the joined `ContentSources` record (`name`, `license`, `attributionText`, `licenseDocUrl`, `verificationStatus`) with no hardcoded strings.
   - Throws descriptive `StateError` if source provenance cannot be resolved.
   - Verified via tests in `test/data/repositories/quran_repository_test.dart` verifying dynamic provenance mapping and omission of unprovenanced items.

---

## Database schema & migration decision

- `NoorDatabase.schemaVersion` is kept at **1** as the pre-production baseline.
- Because the application has no production releases, no deployed databases, and contains zero religious content or user rows, updating the table constraints directly in schema version 1 is standard and avoids introducing superfluous pre-release migrations.
- The migration policy in `lib/data/database/drift/migrations/README.md` and `noor_database.dart` is documented: all subsequent post-release changes will increment `schemaVersion` to 2+ and provide non-destructive additive steps in `onUpgrade`.

---

## Current component breakdown

### Genuinely implemented
- `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, `l10n.yaml`
- ARB files (`lib/l10n/app_en.arb`, `app_ar.arb`) with English & Arabic translations
- Domain entities (`lib/domain/entities/*.dart`): `Ayah`, `HadithItem`, `AdhkarItem`, `TranslationText`, `ContentProvenance`
- Content provider interfaces (`lib/data/content_providers/*.dart`)
- Drift schema version 1 with 11 tables, foreign keys enforced via PRAGMA, and composite uniqueness constraints on `QuranAyahs` and `DownloadedAudio`
- `DatabaseQuranRepository` with inner-join provenance resolution
- `GoRouter` configuration with 13 routes and localized `AppErrorScreen`
- Material 3 theme (`AppTheme.light()`, `AppTheme.dark()`) with spiritual palette (teal/gold)
- `DevelopmentPlaceholderScreen` and `AttributionBadge`
- Tanzil Arabic Quran content import pipeline (`tool/content_import/src/tanzil/`, CLI `tool/content_import/bin/import.dart`)
- Canonical seed database generator producing `tool/content_import/output/noor.sqlite` and `manifest.json`
- Packaged Flutter assets (`assets/database/noor.sqlite` and `assets/database/manifest.json`)
- `DatabaseInstaller` (`lib/data/database/database_installer.dart`) with atomic, fail-closed first-launch installation and user data protection
- Database lazy connection (`lib/data/database/drift/connection/connection.dart`) wired with `DatabaseInstaller`

### Scaffold only (deliberately NOT yet implemented)
- **Quran UI**: `QuranHomeScreen` renders placeholder screen; no reader or surah list yet.
- **Prayer UI**: `PrayerHomeScreen` renders placeholder screen; no adhan calculation or times UI yet.
- **Qibla UI**: `QiblaHomeScreen` renders placeholder screen; no compass sensor UI yet.
- **Hadith UI**: `HadithHomeScreen` renders placeholder screen; no corpus browsing UI yet.
- **Adhkar UI**: `AdhkarHomeScreen` renders placeholder screen; no category browsing or counters yet.
- **Tasbeeh UI**: `TasbeehHomeScreen` renders placeholder screen; no interactive counter UI yet.
- **Calendar UI**: `CalendarHomeScreen` renders placeholder screen; no Hijri calendar UI yet.
- **Good Deeds UI**: `GoodDeedsHomeScreen` renders placeholder screen; no daily reminder UI yet.
- **Sharing UI**: `SharingHomeScreen` renders placeholder screen; no card generator UI yet.
- **Settings functionality**: `SettingsHomeScreen` renders placeholder screen; no theme or language persistence yet.
- **Services**: `AudioPlaybackService`, `NotificationService`, `ConnectivityService` are abstract interfaces.
- **Translations (QuranEnc)**: English translation importer not yet implemented.
- **Hadith & Adhkar content**: Importers not yet implemented.
- **Platform directories**: `android/` and `ios/` do not exist yet.

### Religious content status
- **Arabic Quran (Tanzil Uthmani)**: Imported and verified in `tool/content_import/output/noor.sqlite` (114 Surahs, 6,236 Ayahs).
- **Translations**: Not yet imported.
- **Hadith**: Not yet imported.
- **Adhkar**: Not yet imported.
