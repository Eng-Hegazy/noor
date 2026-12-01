# NOOR | نور — Final GitHub Cleanup & Verification Report

**Date:** December 2, 2026  
**Repository:** `https://github.com/Eng-Hegazy/noor`  
**Branch:** `feat/roadmap-implementation`

---

## 1. Files Changed

- [README.md](README.md) — cleaned up public presentation and removed static test/formatting counts.
- [.github/workflows/ci.yml](.github/workflows/ci.yml) — added `dart run build_runner build --delete-conflicting-outputs` after `flutter pub get` in both `verify` and `android-debug-build` jobs (because `*.g.dart` is in `.gitignore`).
- [NOOR_FINAL_GITHUB_CLEANUP_REPORT.md](NOOR_FINAL_GITHUB_CLEANUP_REPORT.md) — this report.

---

## 2. Information Removed or Corrected

- **Removed Static Test & Formatting Counts from `README.md`:** Removed static numerical claims (`554 passed, 1 failed, 0 skipped`, `204 of 242 files differ`, and static analyzer counts) so the public README relies on the live GitHub Actions CI badge and reproducible local commands rather than static counts that go stale.
- **Updated Quick Start & CI Codegen:** Documented `dart run build_runner build --delete-conflicting-outputs` for fresh clones and added it to `.github/workflows/ci.yml` so `noor_database.g.dart` is generated before `flutter analyze`, `flutter test`, and `flutter build apk --debug`.

---

## 3. Screenshot Preservation Confirmation

- **Preserved Intact:** All existing screenshots in `docs/screenshots/` (`02_home_ar.png`, `03_home_en.png`, `07_quran_reader_amiri.png`, `02_prayer_times_cairo.png`, `04_qibla_compass.png`, `09_remembrance_adhkar.png`) and all Markdown image references in `README.md` were preserved untouched.

---

## 4. License & Legal Documentation Review

- **Preserved Intact:** `COPYRIGHT`, `LICENSE-DRAFT.md` (`DRAFT — NOT YET LEGALLY APPROVED`), `CLA-DRAFT.md` (`DRAFT — NOT YET LEGALLY APPROVED`), `OWNERSHIP_AND_RIGHTS.md`, `BRANDING.md`, `THIRD_PARTY_LICENSE_AUDIT.md`, `LEGAL_REVIEW_CHECKLIST.md`, `NOOR_LICENSE_LEGAL_REVIEW_NOTES.md`, and `licenses/THIRD_PARTY_NOTICES.md` remain intact and consistent with NOOR's non-commercial charitable direction.

---

## 5. Security Review Findings

- **Changed & Tracked Files:** Zero secrets, API keys, signing keystores, or personal data in any changed or tracked files.
- **Git History:** Zero `.env`, `.jks`, `.keystore`, `key.properties`, `.p12`, or `.p8` files in Git history.
- **Local Untracked Files:** `backend/.env`, `android/key.properties`, `android/app/upload-keystore.jks`, `noor-googleplay/`, and `assets/audio/` remain untracked and excluded.

---

## 6. Exact Verification Commands & Results

| Command | Result |
| :--- | :--- |
| `flutter analyze --no-pub` | **PASSED** — `No issues found!` (Exit Code 0) |
| `dart run tool/licensing/validate_release_licensing.dart --mode=release` | **PASSED** — `NOOR RELEASE LICENSING GATE: PASSED` (Exit Code 0) |
| `flutter test --no-pub` | **554 passed, 1 failed, 0 skipped** (Exit Code 1) |

### Remaining Genuine Failure
- `test/services/audio/kfgqpc_audio_catalog_test.dart:119` (`KfgqpcAudioCatalog` sets `isLicenseVerified: true` per KFGQPC public grant, while the test asserts `isFalse`). Preserved unchanged without weakening test assertions.

---

## 7. GitHub Metadata Status

- `gh` CLI and a GitHub API write token are not configured in this environment, so repository metadata cannot be updated via CLI. Recommended settings for GitHub UI (`Settings -> About`):
  - **Description:** `NOOR — A Free, Offline-First Islamic App`
  - **Topics:** `islamic-app`, `quran`, `flutter`, `offline-first`, `prayer-times`, `islamic-technology`

---

## 8. Publication Details

- **Target Remote:** `origin` (`git@github.com:Eng-Hegazy/noor.git`)
- **Commit Message:** `chore(docs): finalize NOOR public repository presentation`
- **Branch:** `feat/roadmap-implementation` (`https://github.com/Eng-Hegazy/noor/tree/feat/roadmap-implementation`)
