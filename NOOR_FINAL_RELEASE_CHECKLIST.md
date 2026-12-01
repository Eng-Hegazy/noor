# NOOR | نور — Final Release Checklist

**Repository:** `https://github.com/Eng-Hegazy/noor`  
**Branch:** `feat/roadmap-implementation`

---

## 1. CI, Build & Code Quality

- [x] `flutter pub get` succeeds (`VERIFIED`)
- [x] `flutter analyze` passes with **0 issues** (`VERIFIED`)
- [x] `pubspec.yaml` `- assets/audio/` entry removed so clean CI checkouts do not fail on missing unverified audio (`FIXED`)
- [x] `dart run tool/licensing/validate_release_licensing.dart --mode=release` passes (`VERIFIED`)
- [x] `.github/workflows/ci.yml` configured with `permissions: contents: read`, Flutter `3.47.5` caching, and advisory formatting (`FIXED`)
- [ ] `flutter test --no-pub` 100% passing — currently **554 passed, 1 failed, 0 skipped** (1 remaining discrepancy in `test/services/audio/kfgqpc_audio_catalog_test.dart:119` regarding `isLicenseVerified`)
- [ ] Optional: dedicate a separate PR to `dart format` (204 of 242 files differ)

## 2. Licensing & Governance

- [x] `COPYRIGHT`, `LICENSE-DRAFT.md`, `CLA-DRAFT.md`, `OWNERSHIP_AND_RIGHTS.md`, `BRANDING.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `THIRD_PARTY_LICENSE_AUDIT.md`, `LEGAL_REVIEW_CHECKLIST.md`, `NOOR_LICENSE_LEGAL_REVIEW_NOTES.md` present and consistent (`VERIFIED`)
- [x] All draft legal documents explicitly marked `DRAFT — NOT YET LEGALLY APPROVED` (`VERIFIED`)
- [ ] Legal counsel sign-off on `LICENSE-DRAFT.md` and `CLA-DRAFT.md` (`BLOCKER` for accepting external PRs / finalizing `LICENSE`)
- [ ] Maintainer/legal decision on `KfgqpcAudioCatalog` (`isLicenseVerified: true` vs test `isFalse`)
- [ ] Scholarly fiqh review (`RSK-RELIG-03`) for worship pause terminology

## 3. Security & Privacy

- [x] Git history verified clean of `.env`, `.jks`, `.keystore`, `key.properties`, `.p12`, `.p8` (`VERIFIED`)
- [x] `PRIVACY.md` and `SECURITY.md` verified against implementation (`VERIFIED`)
- [x] `backend/.env`, `android/key.properties`, `android/app/upload-keystore.jks`, `noor-googleplay/` untracked and excluded (`VERIFIED`)

## 4. Public Repository Presentation

- [x] `README.md` verified with working links, intact GitHub screenshots, Quick Start (`flutter run`), engineering decisions, and explicit status labels (`IMPLEMENTED`, `PARTIALLY IMPLEMENTED`, `PLANNED`, `UNCONFIRMED`) (`VERIFIED`)
- [ ] Set GitHub repository metadata (Description, Topics, Social Preview `store_assets/feature_graphic_1024x500.png`) and confirm default branch on GitHub
