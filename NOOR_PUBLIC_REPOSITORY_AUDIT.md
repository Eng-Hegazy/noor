# NOOR | نور — Public GitHub Repository Audit

**Audit Date:** December 2, 2026  
**Repository:** `https://github.com/Eng-Hegazy/noor` (Local: `c:\noor3\noor-flutter-scaffold-fixed\noor`)  
**Branch:** `feat/roadmap-implementation` (synced with `origin/feat/roadmap-implementation` at `668d22d`)

---

## Overall Recommendation

**`NOT READY — BLOCKERS REMAIN`**

While the repository structure, privacy posture, third-party package licensing, and documentation are strong, **3 concrete blockers** remain before the public repository can pass CI cleanly and be considered release-ready:
1. `pubspec.yaml` still declares `- assets/audio/`, which is intentionally excluded from Git pending audio rights clearance — causing CI `android-debug-build` to fail on a clean checkout.
2. `flutter test --no-pub` has **5 remaining test failures** (out of 555) due to test-vs-code discrepancies (`onboarding_startup_test.dart`, `quran_reading_modes_test.dart`, `kfgqpc_audio_catalog_test.dart`).
3. `LICENSE-DRAFT.md` and `CLA-DRAFT.md` are **unreviewed legal drafts** (`COPYRIGHT` reserves all rights until legal counsel finalizes `LICENSE`).

---

## 1. Repository Condition

- **`[VERIFIED]` Remote Sync:** Local `HEAD` was fast-forward merged with `origin/feat/roadmap-implementation` (`f1b1583..668d22d`) without rewriting history.
- **`[VERIFIED]` Tracked vs. Untracked Separation:** Secrets (`backend/.env`, `android/key.properties`, `android/app/upload-keystore.jks`), large release binaries (`noor-googleplay/*.apk`, `*.aab`), unverified audio (`assets/audio/*.mp3`), and ~150+ local debug dumps (`*.xml`, `*.png`) remain untracked and excluded from Git.
- **`[WARNING]` Default Branch Name:** Only `feat/roadmap-implementation` is pushed to `origin`; `master` / `main` has not been aligned as the public default branch.

## 2. README Improvements

- **`[FIXED]` Opening & Formatting:** Restored missing em-dash in the subtitle from `668d22d` and linked [`OWNERSHIP_AND_RIGHTS.md`](OWNERSHIP_AND_RIGHTS.md).
- **`[FIXED]` Honest Status Labels:** Classified all capabilities explicitly as `IMPLEMENTED`, `PARTIALLY IMPLEMENTED`, `PLANNED`, or `UNCONFIRMED`.
- **`[FIXED]` Live Verification Numbers:** Updated `README.md` with post-fix `flutter analyze --no-pub` (**0 issues**) and `flutter test --no-pub` (**550 passed, 5 failed**) results and documented the `assets/audio/` CI caveat.
- **`[VERIFIED]` GitHub Metadata Recommendations:**
  - **Description:** `A free, offline-first Islamic application built for everyone — ad-free, tracker-free, Zero-AI (V1–V3).`
  - **Topics:** `flutter`, `dart`, `quran`, `islamic-app`, `offline-first`, `privacy`, `prayer-times`, `qibla`, `riverpod`, `drift`
  - **Social Preview:** `store_assets/feature_graphic_1024x500.png` (local untracked asset; upload via GitHub Settings if desired)
  - **Templates & Policies:** `.github/ISSUE_TEMPLATE/`, `.github/PULL_REQUEST_TEMPLATE.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md` are all in place.

## 3. License and Governance Findings

- **`[VERIFIED]` Draft Transparency:** [`LICENSE-DRAFT.md`](LICENSE-DRAFT.md) and [`CLA-DRAFT.md`](CLA-DRAFT.md) are explicitly marked `DRAFT — NOT YET LEGALLY APPROVED`.
- **`[FIXED]` Ownership Boundaries:** Created [`OWNERSHIP_AND_RIGHTS.md`](OWNERSHIP_AND_RIGHTS.md) separating NOOR Project copyright, contributor copyright retention, brand/trademark rights (`BRANDING.md`), and third-party rights.
- **`[BLOCKER]` Final Legal Review:** No binding `LICENSE` file exists yet; external PRs cannot be merged under finalized terms until counsel completes [`NOOR_LICENSE_LEGAL_REVIEW_NOTES.md`](NOOR_LICENSE_LEGAL_REVIEW_NOTES.md).

## 4. Third-Party Licensing Findings

- **`[VERIFIED]` Direct Packages (22/22):** All 22 direct dependencies in `pubspec.yaml` use permissive MIT or BSD-3-Clause licenses.
- **`[VERIFIED]` Core Texts & Fonts:** Tanzil Quran text (`CC BY 3.0`), Talal Itani ClearQuran (`CC BY-ND 4.0` + commercial waiver), Amiri fonts (`SIL OFL 1.1`), HadeethEnc snapshots (7 conditions), and NOAA WMM2025 + AOSP (`Public Domain` + `Apache 2.0`).
- **`[BLOCKER]` Bundled Adhan Audio (`assets/audio/*.mp3`):** 6 local untracked MP3 files remain `UNVERIFIED` / `POTENTIAL_CONFLICT` (`adhan_alafasy.mp3`, `adhan_abdulbasit.mp3`, `adhan_refaat.mp3`, `adhan*.mp3`), and `- assets/audio/` is still listed in `pubspec.yaml`.
- **`[WARNING]` Qari Anas Adam (Wikimedia `CC BY-SA 4.0`):** On-wiki declaration exists, but no signed performer release/VRT ticket is on file.

## 5. Test Results

- **Before Fixes:** `549 passed, 6 failed` (555 total); `flutter analyze`: 1 info issue.
- **Fixes Applied:**
  1. [`test/features/qibla/qibla_visual_direction_test.dart`](test/features/qibla/qibla_visual_direction_test.dart) — added missing trailing comma at line 118.
  2. [`test/features/prayer/prayer_screen_test.dart`](test/features/prayer/prayer_screen_test.dart) — updated lines 47–52 from `findsOneWidget` to `findsWidgets` so the test is not brittle when any prayer appears in both the next-prayer banner and the timetable.
- **After Fixes:**
  - **`[FIXED]` `flutter analyze --no-pub`:** **0 issues found** (0 errors, 0 warnings, 0 infos).
  - **`[VERIFIED]` `flutter test --no-pub`:** **550 passed, 5 failed** (555 total).
  - **`[VERIFIED]` `dart run tool/licensing/validate_release_licensing.dart --mode=release`:** **PASSED** (Exit Code 0).
- **Remaining 5 Test Failures (`[BLOCKER]`):**
  1. `test/features/onboarding/onboarding_startup_test.dart` (3 tests: #2, #4, #5) — `HomeScreen` not found after tapping Continue (async Drift `setLanguage` / navigation timing in widget test).
  2. `test/features/quran/quran_reading_modes_test.dart` (1 test: #5) — expects `'تلاوة السورة المتصلة'` dialog, which is skipped when `currentReciter.supportsAyahPlayback` is `true`.
  3. `test/services/audio/kfgqpc_audio_catalog_test.dart` (1 test) — expects `isLicenseVerified == false`, while `lib/services/audio/kfgqpc_audio_catalog.dart` has `isLicenseVerified: true`.

## 6. Formatting Results

- **`[WARNING]` `dart format --output=none --set-exit-if-changed lib test`:** **204 of 242 files** differ from `dart format` (historical baseline). Configured as `continue-on-error: true` in `.github/workflows/ci.yml` so formatting drift is visible without blocking CI.

## 7. Security Findings

- **`[VERIFIED]` Git History Clean:** 0 `.env`, `.jks`, `.keystore`, `key.properties`, `.p12`, or `.p8` files in Git history.
- **`[VERIFIED]` Privacy & Network:** Zero ads, zero analytics/Firebase SDKs, `android:usesCleartextTraffic="false"`, on-device location & local notifications only.
- **`[WARNING]` Local Working Directory Hygiene:** Untracked `backend/.env`, `android/key.properties`, `android/app/upload-keystore.jks`, and ~150+ local debug `.png`/`.xml` files exist locally; keep them out of `git add`.

## 8. Image and Link Verification

- **`[VERIFIED]` Links:** All 25+ relative file paths and image paths in `README.md` exist on disk.
- **`[VERIFIED]` Screenshot Quality & Privacy:** Inspected `docs/screenshots/03_home_en.png` and `07_quran_reader_amiri.png` — sharp, real device screenshots with zero personal data.
- **`[WARNING]` Screenshot Currency:** `docs/screenshots/02_home_ar.png`, `03_home_en.png`, `07_quran_reader_amiri.png`, `02_prayer_times_cairo.png`, `04_qibla_compass.png`, and `09_remembrance_adhkar.png` reflect the earlier 4-tab bottom bar (`Home`, `Qur'an`, `Prayer & Qibla`, `Remembrance`), whereas `v1.0.0+1` uses (`Home`, `Qur'an`, `Worship`, `Library`). Recommended new device captures: Home (`ar`/`en`), Worship tab, Library tab, and Quran Reader (`v1.0.0+1`).

## 9. Exact Changed File List (Local, Uncommitted)

- **Modified:**
  - `README.md` (fast-forwarded `668d22d`, then updated status labels, test/analyze counts, and `OWNERSHIP_AND_RIGHTS.md` link)
  - `test/features/qibla/qibla_visual_direction_test.dart`
  - `test/features/prayer/prayer_screen_test.dart`
- **Created:**
  - `OWNERSHIP_AND_RIGHTS.md`
  - `NOOR_PUBLIC_REPOSITORY_AUDIT.md`
  - `NOOR_PUBLIC_RELEASE_CHECKLIST.md`
  - `NOOR_LICENSE_LEGAL_REVIEW_NOTES.md`

## 10. Git Diff Summary

- Local `HEAD` was fast-forwarded from `f1b1583` to `668d22d` (`README.md` 1 line).
- Pending local uncommitted changes: 3 tracked files modified (`README.md`, `test/features/qibla/qibla_visual_direction_test.dart`, `test/features/prayer/prayer_screen_test.dart`) + 4 new markdown deliverables (`OWNERSHIP_AND_RIGHTS.md`, `NOOR_PUBLIC_REPOSITORY_AUDIT.md`, `NOOR_PUBLIC_RELEASE_CHECKLIST.md`, `NOOR_LICENSE_LEGAL_REVIEW_NOTES.md`).
- **Zero** changes to `lib/`, `pubspec.yaml`, `pubspec.lock`, `android/`, or `ios/`.

## 11. Remaining Blockers

1. Resolve `- assets/audio/` in `pubspec.yaml` (remove or supply cleared audio) so CI `android-debug-build` passes on a clean clone.
2. Resolve the 5 remaining test failures (`onboarding_startup_test.dart`, `quran_reading_modes_test.dart`, `kfgqpc_audio_catalog_test.dart`).
3. Complete legal counsel review of `LICENSE-DRAFT.md` and `CLA-DRAFT.md`.

## 12. Recommended Next Steps

1. Review this audit, `NOOR_PUBLIC_RELEASE_CHECKLIST.md`, and `NOOR_LICENSE_LEGAL_REVIEW_NOTES.md`.
2. Approve committing and pushing the local documentation + 2 test fixes (still **not pushed**).
3. Decide whether to remove `- assets/audio/` from `pubspec.yaml` and fix the 5 remaining test discrepancies in a follow-up PR.
4. Set GitHub repository visibility to **Public** and align the default branch once ready.
