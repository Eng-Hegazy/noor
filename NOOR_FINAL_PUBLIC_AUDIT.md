# NOOR | نور — Final Public Repository Stabilization & Audit

**Audit Date:** December 2, 2026  
**Repository:** `https://github.com/Eng-Hegazy/noor` (Local: `c:\noor3\noor-flutter-scaffold-fixed\noor`)  
**Current Branch & Commit:** `feat/roadmap-implementation` at `7535ee6` (with local uncommitted stabilization fixes)

---

## Final Status

**`BLOCKED — CRITICAL ISSUES REMAIN`**

All safely fixable static analysis, CI asset-manifest, and test-harness issues have been resolved locally (`flutter analyze`: **0 issues**; `flutter test`: **554 / 555 passing**). However, **2 remaining items** block a 100% green CI run and finalized legal release:
1. `test/services/audio/kfgqpc_audio_catalog_test.dart:119` still fails because `lib/services/audio/kfgqpc_audio_catalog.dart` sets `isLicenseVerified: true` while the test asserts `isFalse` (intentionally **not** weakened without maintainer/legal confirmation).
2. `LICENSE-DRAFT.md` and `CLA-DRAFT.md` remain **unreviewed legal drafts** (`COPYRIGHT` reserves all rights until counsel finalizes `LICENSE`).

---

## 1. Exact Files Changed (Local, Uncommitted)

- **Modified (5 tracked files):**
  - `pubspec.yaml` — removed `- assets/audio/` (0 references in `lib/` or `test/`; local `assets/audio/` files preserved on disk).
  - `test/features/onboarding/onboarding_startup_test.dart` — mocked `dexterous.com/flutter/local_notifications` and `org.noor.noor/alarm` `MethodChannel`s and awaited async microtasks (`tester.runAsync`).
  - `test/features/quran/quran_reading_modes_test.dart` — overrode `audioProvider` with `DefaultAudioProvider(clearedReciters: const [DefaultAudioProvider.anasAdamReciter])` for continuous-Surah dialog verification.
  - `.github/workflows/ci.yml` — added explicit `permissions: contents: read`.
  - `README.md` — updated verified test/analyze counts (`554 passed, 1 failed, 0 skipped`) and documented `assets/audio/` exclusion.
- **Created (3 deliverables):**
  - `NOOR_FINAL_PUBLIC_AUDIT.md`
  - `NOOR_FINAL_RELEASE_CHECKLIST.md`
  - `NOOR_FINAL_TEST_REPORT.md`

### Git Diff Summary (Tracked Files)
`5 files changed, 103 insertions(+), 9 deletions(-)` (+ 3 new markdown reports). Zero changes to `lib/`, `android/`, `ios/`, or `pubspec.lock`.

---

## 2. Root Cause of Previous CI Failure & Fixes Applied

- **`[FIXED]` CI Run `46757065627` (`7535ee6`) Step 6 (`Run static analysis`):** Failed on `ubuntu-latest` because `pubspec.yaml` declared `- assets/audio/`, which does not exist in the public Git repository (excluded pending audio rights clearance). Removing `- assets/audio/` from `pubspec.yaml` resolves the clean-checkout analyzer failure.
- **`[FIXED]` `onboarding_startup_test.dart` (#2, #4, #5):** Failed with `MissingPluginException` on `dexterous.com/flutter/local_notifications` inside `NotificationPreferencesNotifier.syncSchedule()`. Fixed with `MethodChannel` mocks and `tester.runAsync` pump.
- **`[FIXED]` `quran_reading_modes_test.dart` (#5):** Failed because `DefaultAudioProvider.allClearedReciters` defaults to `husaryReciter` (`supportsAyahPlayback: true`). Fixed by overriding `audioProvider` with `anasAdamReciter` (`supportsAyahPlayback: false`).
- **`[UNCONFIRMED]` `kfgqpc_audio_catalog_test.dart:119`:** Test asserts `isLicenseVerified == false`, while `KfgqpcAudioCatalog` sets `isLicenseVerified: true`. Left untouched for maintainer/legal confirmation.

---

## 3. Quality, Analysis, Formatting & Build Results

- **`[VERIFIED]` `flutter pub get`:** Exit Code 0.
- **`[VERIFIED]` `flutter analyze`:** **0 issues found** (0 errors, 0 warnings, 0 infos).
- **`[WARNING]` `flutter test --no-pub`:** **554 passed, 1 failed, 0 skipped** (555 total).
- **`[VERIFIED]` `dart run tool/licensing/validate_release_licensing.dart --mode=release`:** **PASSED** (Exit Code 0).
- **`[WARNING]` `dart format --output=none --set-exit-if-changed lib test`:** **204 of 242 files** differ from `dart format` (kept `continue-on-error: true` in `ci.yml` to avoid a noisy 204-file formatting rewrite).
- **`[UNCONFIRMED]` `flutter build apk --debug --no-pub`:** Timed out after 180s+ in `Running Gradle task 'assembleDebug'...` in this environment.

---

## 4. Security & Git History Review

- **`[VERIFIED]` Git History Clean:** 0 `.env`, `.jks`, `.keystore`, `key.properties`, `.p12`, or `.p8` files in Git history.
- **`[VERIFIED]` Privacy & App Permissions:** Zero ads, zero analytics/Firebase SDKs, `android:usesCleartextTraffic="false"`, on-device location and local notifications only (`PRIVACY.md`).
- **`[VERIFIED]` Local Sensitive Files Excluded:** `backend/.env`, `android/key.properties`, `android/app/upload-keystore.jks`, `noor-googleplay/`, and `assets/audio/` remain untracked.

---

## 5. License, Third-Party Content & Remaining Legal Risks

- **`[VERIFIED]` Direct Packages (22/22):** All 22 direct dependencies in `pubspec.yaml` use MIT or BSD-3-Clause licenses (`THIRD_PARTY_LICENSE_AUDIT.md`).
- **`[VERIFIED]` Core Texts & Fonts:** Tanzil Quran text (`CC BY 3.0`), ClearQuran (`CC BY-ND 4.0` + author waiver), Amiri fonts (`SIL OFL 1.1`), HadeethEnc snapshots (7 conditions), NOAA WMM2025 + AOSP (`Public Domain` + `Apache 2.0`).
- **`[BLOCKER]` Draft License & CLA:** `LICENSE-DRAFT.md` and `CLA-DRAFT.md` require legal counsel review before publishing a binding `LICENSE` (`NOOR_LICENSE_LEGAL_REVIEW_NOTES.md`).
- **`[WARNING]` Audio Rights:** Local `assets/audio/*.mp3` remain excluded (`UNVERIFIED` / `POTENTIAL_CONFLICT`); Qari Anas Adam (`CC BY-SA 4.0` on Wikimedia) lacks a signed performer release; KFGQPC `isLicenseVerified` discrepancy remains open.

---

## 6. README & Repository Metadata Recommendations

- **`[VERIFIED]` README & Screenshots:** `README.md` uses explicit `IMPLEMENTED` / `PARTIALLY IMPLEMENTED` / `PLANNED` / `UNCONFIRMED` labels, verified links, and working GitHub screenshots (preserved untouched per user confirmation).
- **Recommended GitHub Metadata (not applied automatically):**
  - **Description:** `A free, offline-first Islamic application built for everyone — ad-free, tracker-free, Zero-AI (V1–V3).`
  - **Website:** None (or future project landing page)
  - **Topics:** `flutter`, `dart`, `quran`, `islamic-app`, `offline-first`, `privacy`, `prayer-times`, `qibla`, `riverpod`, `drift`
  - **Social Preview Image:** `store_assets/feature_graphic_1024x500.png`
