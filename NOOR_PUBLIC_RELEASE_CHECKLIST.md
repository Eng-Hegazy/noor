# NOOR | نور — Public Release Checklist

Use this checklist before declaring the public GitHub repository (`Eng-Hegazy/noor`) fully release-ready.

---

## 1. Code Quality, Tests & CI

- [x] `flutter analyze --no-pub` passes with **0 issues**
- [x] `dart run tool/licensing/validate_release_licensing.dart --mode=release` passes (Exit Code 0)
- [ ] `flutter test --no-pub` passes 100% (currently **550 / 555**; 5 failures remain in `onboarding_startup_test.dart`, `quran_reading_modes_test.dart`, `kfgqpc_audio_catalog_test.dart`)
- [ ] Resolve `- assets/audio/` in `pubspec.yaml` (either remove entry or add formally cleared audio) so `.github/workflows/ci.yml` `android-debug-build` succeeds on a clean clone
- [ ] Optional: run `dart format` in a dedicated formatting PR (currently 204/242 files differ)

## 2. Licensing, IP & Governance

- [x] `COPYRIGHT`, `LICENSE-DRAFT.md`, `CLA-DRAFT.md`, `OWNERSHIP_AND_RIGHTS.md`, `BRANDING.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, and `THIRD_PARTY_LICENSE_AUDIT.md` created
- [ ] Legal counsel review of `LICENSE-DRAFT.md` -> publish binding `LICENSE`
- [ ] Legal counsel review of `CLA-DRAFT.md` -> finalize contributor workflow before merging external PRs
- [ ] Obtain performer/master clearance for Qari Anas Adam (`CC BY-SA 4.0` on Wikimedia) or document risk acceptance
- [ ] Obtain scholarly fiqh review (`RSK-RELIG-03`) for worship pause terminology

## 3. Security & Privacy

- [x] Git history verified clean of `.env`, `.jks`, `.keystore`, and `key.properties`
- [x] `PRIVACY.md` and `SECURITY.md` verified against codebase (`usesCleartextTraffic="false"`, zero ad/analytics SDKs)
- [ ] Keep `backend/.env`, `android/key.properties`, `android/app/upload-keystore.jks`, and `noor-googleplay/` untracked/local-only

## 4. Presentation & GitHub Settings

- [x] `README.md` rewritten with verified links, screenshots, Quick Start, engineering decisions, and honest status labels
- [ ] Capture updated `v1.0.0+1` screenshots (Home, Worship, Library, Quran Reader) to replace Oct 8 screenshots
- [ ] Set GitHub repository description, topics, social preview (`store_assets/feature_graphic_1024x500.png`), and **Public** visibility
- [ ] Set default branch (`main` / `master` or `feat/roadmap-implementation`) on GitHub
