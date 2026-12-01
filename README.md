# NOOR | نور

**A free, offline-first Islamic application built for everyone — focused on privacy, accessibility, religious accuracy, and lasting charitable benefit (*Sadaqah Jariyah*).**

[![NOOR CI](https://github.com/Eng-Hegazy/noor/actions/workflows/ci.yml/badge.svg)](https://github.com/Eng-Hegazy/noor/actions/workflows/ci.yml)

---

## Why NOOR Exists

Many Islamic mobile applications require user accounts, embed advertising SDKs, collect location telemetry, or depend on constant internet connectivity. **NOOR | نور** solves this by providing a complete, dignified daily worship and Quran companion that runs **offline-first on your device** with **zero ads, zero tracking, zero mandatory accounts, and zero AI-generated religious content** in V1–V3.

NOOR is designed for Muslims worldwide — in both Arabic (`ar`, RTL) and English (`en`, LTR) — including users in low-connectivity environments and anyone who wants verifiable, cited Islamic texts without commercial surveillance.

---

## Application Preview

Actual screenshots captured from NOOR running on Android:

| Home (Arabic RTL) | Home (English LTR) | Quran Reader (Amiri Uthmani) | Prayer Times & Qibla |
| :---: | :---: | :---: | :---: |
| ![Home Arabic](docs/screenshots/02_home_ar.png) | ![Home English](docs/screenshots/03_home_en.png) | ![Quran Reader](docs/screenshots/07_quran_reader_amiri.png) | ![Prayer Times](docs/screenshots/02_prayer_times_cairo.png) |

| Qibla Compass (NOAA WMM2025) | Adhkar & Supplications |
| :---: | :---: |
| ![Qibla Compass](docs/screenshots/04_qibla_compass.png) | ![Adhkar](docs/screenshots/09_remembrance_adhkar.png) |

---

## Demo & Installation Preview

There is **no hosted web demo** of NOOR. NOOR is a native mobile application targeting Android (verified on Android SDK 36 / physical Android hardware) and iOS (requires macOS + Xcode).

To run NOOR locally on a connected Android device or emulator:

---

## Quick Start

**Prerequisites:** Flutter SDK (`>=3.22.0`, verified on **Flutter 3.47.5** / **Dart 3.13.4**), Android SDK (**API 36**), and a connected device or emulator.

```bash
flutter run
```

`flutter run` resolves `pubspec.yaml` dependencies, runs `flutter gen-l10n` localization generation, and launches the app on your connected target.

---

## Tests, Static Analysis & CI

NOOR includes a GitHub Actions workflow at [`.github/workflows/ci.yml`](.github/workflows/ci.yml) that verifies formatting (advisory), static analysis, automated tests, the release licensing gate, and Android debug APK compilation.

### Local Verification Commands & Current Observed Status

| Check | Command | Current Observed Result (Local) |
| :--- | :--- | :--- |
| **Static Analysis** | `flutter analyze --no-pub` | **0 issues found** (0 errors, 0 warnings, 0 infos) |
| **Automated Tests** | `flutter test --no-pub` | **550 passed, 5 failed** (555 total; remaining failures in `onboarding_startup_test.dart`, `quran_reading_modes_test.dart`, `kfgqpc_audio_catalog_test.dart`) |
| **Release Licensing Gate** | `dart run tool/licensing/validate_release_licensing.dart --mode=release` | **PASSED** (Exit Code 0) |
| **Code Formatting** | `dart format --output=none --set-exit-if-changed lib test` | **204 of 242 files** differ from `dart format` (advisory in CI) |

> **CI Note:** `assets/audio/` is intentionally excluded from the public Git repository pending formal audio rights clearance (see [`THIRD_PARTY_LICENSE_AUDIT.md`](THIRD_PARTY_LICENSE_AUDIT.md)). Because `pubspec.yaml` still lists `assets/audio/`, the `android-debug-build` job in `.github/workflows/ci.yml` requires either removing that asset entry or adding cleared audio files before succeeding on CI.

---

## Engineering Decisions & Philosophy

Every major architectural choice in NOOR is documented below with what was decided, why, what problem it addresses, and its trade-offs.

1. **Offline-First Data Model**
   - **What:** Bundled SQLite seed database (`assets/database/noor.sqlite`), local astronomical prayer calculations (`adhan_dart`), local NOAA WMM2025 geomagnetic model, and local JSON Hadith snapshots.
   - **Why:** Worship tools must work reliably in mosques, during travel, and in regions with limited or expensive mobile data.
   - **Problem Addressed:** Eliminates loading spinners, API outages, and server dependency for core daily worship.
   - **Trade-offs:** Larger initial app bundle (~2.5 MB database + fonts) and requires an atomic `DatabaseInstaller` + `SeedContentUpdater` to update read-only content without touching user data.

2. **Strict Local-First Privacy (Zero Ads, Zero Trackers, Zero Accounts)**
   - **What:** No analytics SDKs, no advertising networks, no user login, and `android:usesCleartextTraffic="false"`.
   - **Why:** Prayer habits, location coordinates, and Quran reading history are deeply personal and should never be monetized or profiled.
   - **Problem Addressed:** Eliminates third-party tracking and account friction.
   - **Trade-offs:** No automatic cloud sync; addressed via user-controlled local JSON backup/restore (`BackupRestoreService`) using platform document pickers.

3. **No AI in V1–V3**
   - **What:** Zero LLMs, chatbots, or AI-generated religious explanations anywhere in the codebase.
   - **Why:** AI introduces ongoing API costs, requires cloud connectivity, and risks religious hallucinations or unverified fatwas.
   - **Problem Addressed:** Guarantees 100% deterministic, human-verified, cited Islamic content and keeps operating costs at zero.
   - **Trade-offs:** Search and memorization (Hifz) rely on deterministic algorithms (`QuranSearchService`, tap-to-reveal memorization) rather than voice-recognition AI.

4. **Feature-First Layered Flutter Architecture**
   - **What:** Single cross-platform Flutter codebase organized into `app/`, `core/`, `domain/`, `data/`, `features/`, and `services/`.
   - **Why:** Isolates presentation widgets from repositories, database queries, and platform channels.
   - **Problem Addressed:** Enables testing business logic, astronomical math, and licensing gates independently of UI widgets.
   - **Trade-offs:** More boilerplate files compared to a flat prototype structure.

5. **State Management with Riverpod (`flutter_riverpod`)**
   - **What:** Compile-safe providers (`database_providers.dart`, `location_provider.dart`, `notification_providers.dart`, `settings_provider.dart`).
   - **Why:** Supports clean dependency injection and `ProviderScope` overrides in widget/unit tests without `BuildContext` coupling.
   - **Problem Addressed:** Deterministic testing of time-, location-, and database-dependent UI.
   - **Trade-offs:** Contributors must understand Riverpod's provider lifecycle.

6. **Local Persistence with Drift (`drift` + `sqlite3`)**
   - **What:** Type-safe SQLite Schema Version 2 with Write-Ahead Logging (WAL), foreign keys, and non-destructive additive migrations (`migration_001_to_002.dart`).
   - **Why:** Consolidates user data (bookmarks, last-read, Khatmah plans, worship records, Qada, habits, fasting, notes) into one transactional store.
   - **Problem Addressed:** Prevents data fragmentation across `SharedPreferences` and enables atomic JSON backup/restore.
   - **Trade-offs:** Requires `build_runner` code generation (`noor_database.g.dart`) when schemas change.

7. **Fail-Closed Audio Architecture (`just_audio` + `audio_service`)**
   - **What:** Background-capable playback and resumable HTTP Range downloads (`DefaultAudioProvider`, `AudioDownloadQueueManager`), paired with a strict fail-closed `AudioLicensingException` gate for unverified reciters.
   - **Why:** Many popular Quran audio CDNs lack documented redistribution or master-recording rights.
   - **Problem Addressed:** Prevents accidental distribution of unlicensed sound recordings while keeping verified CC BY-SA 4.0 streaming/caching functional.
   - **Trade-offs:** Most classical reciters remain disabled until formal written clearances are obtained.

8. **Quran Content Integrity & Verbatim Provenance**
   - **What:** SHA-256-locked Tanzil Uthmani text (`noor.sqlite`), Talal Itani's ClearQuran (`en.clearquran.txt`), HadeethEnc snapshots, and an in-house deterministic `QuranTransliterator`.
   - **Why:** Religious texts must never be silently altered, and copyleft/unverified files must not contaminate distribution.
   - **Problem Addressed:** Automated `ReleaseLicensingGate` and `verify_hadeethenc_snapshot.dart` enforce provenance before release builds.
   - **Trade-offs:** Rejects unverified third-party texts even if popular.

9. **Multilingual Architecture (`flutter_localizations` + `gen-l10n`)**
   - **What:** `l10n.yaml` generating `AppLocalizations` from `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, with full RTL/LTR layout support and bundled Amiri / Amiri Quran fonts.
   - **Why:** Ensures native Arabic typography and accessible English support without runtime network translation.
   - **Problem Addressed:** Consistent RTL/LTR rendering across all screens.
   - **Trade-offs:** New UI strings must be maintained across ARB files.

---

## Implemented Features & Honest Status

| Category | Capability | Status |
| :--- | :--- | :--- |
| **Quran** | Uthmani Hafs text (114 Surahs, 6,236 Ayahs, 604 pages), Mushaf & Ayah-by-Ayah modes, ClearQuran English translation, deterministic transliteration, bookmarks, last-read resume, diacritic-insensitive search, Hifz mode | **IMPLEMENTED** |
| **Audio** | `just_audio` + `audio_service` player, resumable Surah/Ayah downloads, pronunciation repeat/speed modal, Qari Anas Adam (27 Surahs, CC BY-SA 4.0) | **IMPLEMENTED** |
| **Audio (Classical Reciters)** | Al-Husary, Al-Minshawi, AbdulBaset, Alafasy, Quran Foundation API (12 reciters) | **PLANNED / GATED** (Fail-closed `AudioLicensingException` pending rights) |
| **Prayer & Alarms** | Offline astronomical prayer times (`adhan_dart`, 7 methods, Shafi/Hanafi), wall-clock IANA timezones, rolling local notifications, Fajr alarm, Android `PrayerAppWidgetProvider` | **PARTIALLY IMPLEMENTED** (Implemented; Android 13+ runtime prompt QA on physical device **UNCONFIRMED**) |
| **Qibla** | Great-circle Kaaba azimuth, offline NOAA WMM2025 Degree-12 spherical harmonic declination (`geomagnetic_service.dart`), circular low-pass compass filter | **IMPLEMENTED** |
| **Hadith & Adhkar** | Forty Hadith of An-Nawawi (42/42) + 25 HadeethEnc supplications with commentary (`HadeethEncDetailSheet`), 28 daily Adhkar, 13/15 Daily Sunnah (2 withheld fail-closed), Ruqyah, Digital Tasbeeh | **IMPLEMENTED** |
| **Tracking & Planning** | Khatmah planner, daily worship tracker & pause mode, Qada tracker, fasting & personal habits, Islamic Share Card studio, Hijri calendar & Ramadan hub | **PARTIALLY IMPLEMENTED** (Implemented; worship pause terminology **UNCONFIRMED** pending scholarly review) |
| **Reference** | 99 Names of Allah, Wudu & Salah guide, Hajj & Umrah guide, Arabic Alphabet & Tajweed guide | **IMPLEMENTED** |
| **Data Safety** | Drift Schema v2, atomic JSON backup/restore via platform document pickers, Content Provenance screen | **IMPLEMENTED** |
| **Platform / Ecosystem** | iOS WidgetKit, additional UI languages beyond Arabic/English | **PLANNED** |

---

## Technology Stack & Architecture

| Layer | Technology |
| :--- | :--- |
| **Framework & Language** | Flutter `>=3.22.0` (verified 3.47.5) • Dart `>=3.4.0 <4.0.0` (verified 3.13.4) |
| **State Management** | `flutter_riverpod` |
| **Navigation** | `go_router` (`StatefulShellRoute.indexedStack` + dedicated routes) |
| **Local Database** | `drift`, `sqlite3`, `sqlite3_flutter_libs`, `shared_preferences`, `flutter_secure_storage` |
| **Audio** | `just_audio`, `audio_service`, `dio` (resumable downloads) |
| **Prayer & Qibla** | `adhan_dart`, `geolocator`, `flutter_compass`, custom NOAA WMM2025 engine |
| **Notifications** | `flutter_local_notifications`, `timezone`, native Android `AlarmPlaybackService` |
| **Localization** | `flutter_localizations`, `intl`, `l10n.yaml` (`ar`, `en`) |
| **Testing** | `flutter_test`, `flutter_lints`, `ReleaseLicensingGate` |

```mermaid
flowchart TD
    UI["Features & Screens (Quran, Prayer, Qibla, Hadith, Adhkar, Worship, Library, Settings)"] --> Router["GoRouter (app_router.dart)"]
    UI --> Providers["Riverpod Providers (settings, location, database, notifications)"]
    Providers --> Repos["Repositories (Quran, Hadith, HadeethEnc, Khatmah, Worship, Settings)"]
    Providers --> Services["Services (PrayerTime, Geomagnetic WMM2025, Audio, Notifications, Backup)"]
    Repos --> Drift["Drift SQLite (noor.sqlite - Schema v2)"]
    Services --> Local["Device Hardware & OS (GPS, Compass, Local Alarms, SAF Picker)"]
    Services -. "Optional HTTPS Audio Only" .-> Wikimedia["Wikimedia Commons (CC BY-SA 4.0)"]
```

---

## Privacy, Security & Roadmap

- **Privacy Architecture:** See [`PRIVACY.md`](PRIVACY.md) for the codebase-verified breakdown of permissions, local storage, and network activity.
- **Security Policy:** See [`SECURITY.md`](SECURITY.md) for private vulnerability reporting (`appnoorsupport@gmail.com`).
- **Roadmap:** See [`ROADMAP.md`](ROADMAP.md) and [`docs/audit/NOOR_MASTER_ROADMAP.md`](docs/audit/NOOR_MASTER_ROADMAP.md).

---

## Contributing

NOOR is a charitable community project. Before contributing, please read:
- [`CONTRIBUTING.md`](CONTRIBUTING.md) — workflow, Zero-AI V1–V3 policy, and third-party asset rules
- [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) — community standards
- [`CLA-DRAFT.md`](CLA-DRAFT.md) — proposed Contributor License Agreement (**draft awaiting legal review**)

---

## Intellectual Property, License Status & Third-Party Notices

- **Copyright & Ownership:** `Copyright © 2026 NOOR Project. All Rights Reserved, except where explicitly stated otherwise.` See [`COPYRIGHT`](COPYRIGHT) and [`OWNERSHIP_AND_RIGHTS.md`](OWNERSHIP_AND_RIGHTS.md).
- **Proposed License Status (`DRAFT`):** NOOR's intended non-commercial license (**NOOR Community Non-Commercial Source License**) is documented in [`LICENSE-DRAFT.md`](LICENSE-DRAFT.md) and is **currently a DRAFT awaiting formal legal review**. Until a final binding `LICENSE` is approved and published, all rights remain reserved and no commercial use or commercial redistribution is authorized without prior written permission. See [`LEGAL_REVIEW_CHECKLIST.md`](LEGAL_REVIEW_CHECKLIST.md).
- **Brand Protection:** See [`BRANDING.md`](BRANDING.md) for rules governing the **NOOR | نور** name, logo, and official vs. unofficial forks.
- **Third-Party License Audit:** See [`THIRD_PARTY_LICENSE_AUDIT.md`](THIRD_PARTY_LICENSE_AUDIT.md) and [`licenses/THIRD_PARTY_NOTICES.md`](licenses/THIRD_PARTY_NOTICES.md). Nothing in `LICENSE-DRAFT.md` relicenses third-party packages, Quranic texts, translations, Hadith corpora, fonts, or audio assets.
