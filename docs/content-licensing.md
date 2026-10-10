# NOOR Content Licensing & Legal Provenance Register

**Document Version:** 2.1 (Release Readiness Milestone & Onboarding Bypass Verification)  
**Date:** October 10, 2026  
**Auditor:** Antigravity Autonomous Verification Engine  
**Project Path:** `C:\noor3\noor-flutter-scaffold-fixed\noor`  
**Classification:** Legal & Intellectual Property Provenance Audit

---

## Executive Summary & Commercial Readiness Notice

This document provides an exhaustive inventory, legal lineage audit, and commercial redistribution assessment of all bundled data, fonts, translations, transliterations, and media assets in NOOR (نور).

> [!WARNING]
> **Commercial Distribution Gate Verdict:** **`BLOCKED BY CONTENT RIGHTS`**  
> While the application code is 100% clean (0 lints, 105/105 passing tests) and Arabic religious texts and fonts are fully cleared, the current build bundles datasets whose upstream licenses impose **ShareAlike copyleft restrictions** (`quran-json` transliteration), uncertified commercial permissions (Saheeh International translation print copyright, modern Hadith/Adhkar translations), and unwired audio features relying on uncontracted third-party CDNs.
>
> Commercial app store distribution must either **exclude/gate the restricted content layers** or obtain explicit written licenses from rights holders prior to commercial release.

---

## 1. Bundled Content Inventory & Integrity Register

Every asset physically packaged within `pubspec.yaml` or bundled into the release APK (`app-release.apk`) has been inspected, SHA-256 hashed, and evaluated:

| Asset Path | Size (Bytes) | SHA-256 Hash | Original Upstream Source & Version | Copyright Holder / Author | Exact License | Commercial Redistribution Suitability | Final Decision |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `assets/database/noor.sqlite` | 2,510,848 | `F984228CDAFE3311B60D9EF26B1F5EB0C45D131D269EE74AFA5AAB3A6EFA8368` | Tanzil Project (`tanzil.net`), `tanzil-uthmani-1.1` (seed text SHA-256: `bf4f57b...`) | Tanzil Project (Hamid Zarrabi-Zadeh) | **CC BY 3.0** | Allowed with attribution and verbatim reproduction (no text alterations). | **`CLEARED`** |
| `assets/database/en.transliteration.txt` | 662,592 | `24064DAE0EF39F1870DC3D2CAA39E5FD4BC75320c37214031cf94aa67bb83875` | `quran-json@3.1.2` (Risan Bagja Pradana) / Tanzil `en.transliteration` | Risan Bagja Pradana / Tanzil Community Contributors | **CC BY-SA 4.0** *(Erroneously reported earlier as CC BY 4.0)* | **RESTRICTED.** ShareAlike clause requires derivative works to adopt CC BY-SA 4.0. Machine-generated phonetic mapping without scholarly certification. | **`REMOVE FROM COMMERCIAL BUILD`** |
| `assets/database/en.sahih.txt` | 898,049 | `A1778A1A56695D9B59AE910809EC46D9F4A55F05961DE51CD56E6EBCF9040883` | Saheeh International corpus via Tanzil Translation Repository (`en.sahih`) | Abul Qasim Publishing House (Al-Muntada Al-Islami) | Tanzil electronic redistribution terms | **RESTRICTED.** Free electronic distribution is standard for religious dissemination; underlying print copyright remains with Abul Qasim Publishing House. Commercial monetization rights in closed software are uncertified. | **`RESTRICTED / REQUIRES LEGAL REVIEW`** |
| `assets/database/manifest.json` | 516 | `D81E4955DEBF0F27A70ECF919C170DDC32AF7F0A9422B6465125F0B6BA8C1BEB` | NOOR content import pipeline tool metadata | NOOR Project Contributors | **MIT License** | Fully permitted for commercial use, bundling, and distribution. | **`CLEARED`** |
| `assets/fonts/AmiriQuran-Regular.ttf` | 136,920 | `E2A47644762D16BDFB6D33E0D8DB8C6FF30BEAE84150EF5A705316BBD829455C` | Amiri Quran Project (`github.com/aliftype/amiri`) | Khaled Hosny and The Amiri Quran Project Authors (2010–2022) | **SIL OFL 1.1** | Allowed when bundled and embedded within software. Cannot be sold alone as a standalone font. | **`CLEARED`** |
| `assets/fonts/Amiri-Regular.ttf` | 431,116 | `AB391C4147D054C48976E98322AD0EEFE1427AA0E0502A12A4C75D80A70CFCD7` | Amiri Font Project (`github.com/aliftype/amiri`) | Khaled Hosny and The Amiri Project Authors | **SIL OFL 1.1** | Allowed when bundled and embedded within software. | **`CLEARED`** |
| `assets/fonts/Amiri-Bold.ttf` | 413,480 | `CFCCB794268E7D573D857E6D6A67F89CF8A053E8FFD85DFA0C8EC1BB36FC4827` | Amiri Font Project (`github.com/aliftype/amiri`) | Khaled Hosny and The Amiri Project Authors | **SIL OFL 1.1** | Allowed when bundled and embedded within software. | **`CLEARED`** |
| `assets/fonts/OFL.txt` | 4,392 | `B32E3B24E2A943B8ACBF6AB8D5499BFED737D5176091B7341A8C1E7FBCDEB0FA` | SIL International OFL 1.1 standard license text | SIL International | **SIL OFL 1.1 License Text** | Required notice bundled in application package. | **`CLEARED`** |

---

## 2. In-Depth Transliteration Legal Audit & Correction

### 2.1 The License Correction
Previous documentation claimed that the English Latin transliteration dataset bundled in `assets/database/en.transliteration.txt` was licensed under Creative Commons Attribution 4.0 (**CC BY 4.0**).

**Our independent verification refutes this claim:**
- The upstream repository `risan/quran-json` (and its NPM package `quran-json@3.1.2`) is explicitly distributed under **Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)**.
- Section 3(b) of the CC BY-SA 4.0 license stipulates:
  > *"If You Share Adapted Material You produce, the Adapter's License You apply must be a Creative Commons license with the same License Elements... and You must include a copy of, or the URI or hyperlink to, the Adapter's License You apply."*
- Bundling a CC BY-SA dataset into a proprietary, closed-source commercial mobile application creates severe copyleft legal friction. If the mobile application is treated as a derivative work or compilation, rights holders or third parties could argue that the application's data models and associated code must also be licensed under CC BY-SA 4.0.

### 2.2 Content Provenance & Scholarly Certification
- **Machine Generation:** The transliteration in `quran-json` was generated algorithmically from Kemenag (Indonesian Ministry of Religious Affairs) Arabic text using automated phonological rules (Hafs connected reading: idgham, iqlab, sun letters).
- **Lack of Scholarly Review:** The resulting English phonetics (e.g., `alAAalameena`, `Olaika AAala hudan`) have not undergone scholarly proofreading or ecclesiastical certification by Al-Azhar, the King Fahd Complex, or accredited Islamic bodies.
- **Tanzil Lineage Ambiguity:** While Tanzil hosts a legacy `en.transliteration` file, Tanzil explicitly notes in its credits and FAQ that translations and transliterations are community-contributed and disclaims ownership or specific copyright grants.
- **Actionable Recommendation:**
  To maintain a clean commercial release gate:
  1. **Exclude `assets/database/en.transliteration.txt` from the commercial APK build.**
  2. In the Quran Reader UI, gate or disable the transliteration display toggle when transliteration assets are absent.
  3. Do not attempt to use an AI model or script to synthetically generate replacement religious verses without institutional scholarly review.
  4. For future updates, license a professionally certified, unencumbered transliteration dataset (e.g., CC0 / Public Domain or direct publisher grant).

---

## 3. Comprehensive Audit of Other Content Categories

### 3.1 Arabic Quran Text (Tanzil Hafs Uthmani)
- **Status:** **`CLEARED`**
- **Upstream Source:** Tanzil Project (`https://tanzil.net`), version `tanzil-uthmani-1.1`.
- **License Terms:** CC BY 3.0.
- **Compliance Verification:**
  - The SQLite seed database `noor.sqlite` preserves verbatim the 6,236 verses and 114 surahs.
  - No text modifications, deletions, or substitutions have occurred.
  - The required attribution notice and link (`tanzil.net`) are permanently visible to users in **Settings → Content Integrity & Legal Licensing** (`SettingsHomeScreen.dart` lines 264–273).
  - Localization strings in Arabic and English explicitly acknowledge Tanzil.

### 3.2 Saheeh International Translation
- **Status:** **`RESTRICTED / REQUIRES LEGAL REVIEW`**
- **Copyright Owner:** Abul Qasim Publishing House (Al-Muntada Al-Islami), translated by Emily Assami, Mary Kennedy, and Amatullah Bantley (1997).
- **Licensing Reality:** While Saheeh International is widely accessible across online aggregators (Tanzil, QuranEnc, Quran.com) for free electronic distribution, Abul Qasim Publishing House has not released this work into the public domain or under an unencumbered Creative Commons license. Tanzil hosts this translation under an implied open non-commercial grant.
- **Risk Assessment:** For a free, open-source, or non-commercial application, distribution is universally accepted. However, for a commercial app sold on Google Play / Apple App Store (or an app featuring commercial subscriptions), distribution without written permission from Abul Qasim Publishing House presents copyright exposure.

### 3.3 Amiri Quran & Arabic Typography
- **Status:** **`CLEARED`**
- **Bundled Fonts:** `AmiriQuran-Regular.ttf`, `Amiri-Regular.ttf`, `Amiri-Bold.ttf`.
- **Copyright:** Copyright 2010–2022 The Amiri Quran Project Authors (`https://github.com/aliftype/amiri`), designed by Dr. Khaled Hosny.
- **License:** SIL Open Font License, Version 1.1 (`OFL.txt`).
- **Compliance Verification:**
  - The full text of `OFL.txt` (4,392 bytes, SHA-256: `B32E3B24...`) is bundled directly in `assets/fonts/OFL.txt`.
  - The fonts are embedded within the application and are not sold as standalone font files.
  - Font family names (`AmiriQuran`, `Amiri`) are declared per OFL stipulations.

### 3.4 Hadith & Adhkar
- **Status:**
  - **Canonical Arabic Text:** **`CLEARED (Public Domain Islamic Heritage)`**
  - **Modern English Translations & Editorial Notes:** **`RESTRICTED / UNRESOLVED`**
- **Analysis:**
  - **Classical Text:** The primary sayings and prayers compiled in Sahih al-Bukhari, Sahih Muslim, Sunan Abi Dawood, and Jami` at-Tirmidhi originate from the 7th–9th centuries CE and represent universal public domain Islamic heritage.
  - **Modern Translations:** The English translations, transliterations, and thematic classifications bundled in `adhkar_home_screen.dart` (such as Sayyid al-Istighfar and morning/evening du'as) reflect modern editorial translations (e.g., from *Hisn al-Muslim* translated by Darussalam or independent translators). In a commercial release, using modern copyrighted translations without written authorization or verification of public-domain origin constitutes an intellectual property risk.

### 3.5 Computational Algorithms & Metadata
- **Status:** **`CLEARED`**
- **Prayer Calculation Engine:** `adhan_dart` (MIT License) calculates times using pure astronomical mathematics without third-party network APIs.
- **Geomagnetic Qibla Correction:** World Magnetic Model 2025 (`WMM2025`) coefficients in `geomagnetic_service.dart` originate from NOAA/NCEI and are public domain US Federal Government works.
- **Offline City Database:** `city_database.dart` contains coordinates for 100+ global cities, representing uncopyrightable factual geographical data aligned with OpenStreetMap / GeoNames conventions.

---

## 4. Audio Feature Release Status & Risk Assessment

### 4.1 APK Binary Verification
- **Binary Inspected:** `build/app/outputs/flutter-apk/app-release.apk` (64.3 MB, 408 total files).
- **Bundled Audio Files:** **EXACTLY ZERO (0)**. A complete zip inspection confirms no `.mp3`, `.aac`, `.ogg`, `.wav`, or `.m4a` files are packaged within the APK.

### 4.2 Code Status vs. Presentation UI
- **Implemented Backend:** `DefaultAudioProvider` and `JustAudioPlaybackService` provide download orchestration (Dio) and playback wrappers (`just_audio`).
- **Missing Presentation Layer:** The Quran Reader (`quran_reader_screen.dart`) and Quran Home (`quran_home_screen.dart`) have **no UI widgets, playback controls, progress sliders, or reciter selectors wired to the audio providers**.
- **External Endpoints:** The URLs configured in `default_audio_provider.dart` point to:
  - `https://server13.mp3quran.net/husr/` (Sheikh Al-Husary)
  - `https://server7.mp3quran.net/basit/` (Sheikh AbdulBaset)
  - `https://everyayah.com/data/Alafasy_128kbps/` (Sheikh Mishary Alafasy)
- **Legal Impediments:**
  - `mp3quran.net` and `everyayah.com` are community CDNs without a contractual service level agreement (SLA) or commercial API redistribution grant for third-party mobile applications.
  - Sheikh Mishary Rashid Alafasy's recitations are contemporary recordings protected by modern copyright; no commercial redistribution license has been granted to NOOR.
- **Official V1 Release Decision:**
  **`DEFER AUDIO FEATURE FROM V1`**
  - The audio service classes must remain dormant/unwired.
  - The feature must not be marketed or enabled until formal CDN hosting agreements and reciter clearance are executed.
  - Because no UI controls exist, end users suffer no broken features or crashes.

---

## 5. Startup Routing & Language Selection Assessment

### 5.1 Resolution Status: VERIFIED & IMPLEMENTED
- **Commit:** `b3ce343` (`feat(routing): implement deterministic first-launch onboarding and subsequent launch bypass with preference persistence`)
- **Implementation Architecture:**
  - Designed synchronous `OnboardingPreferences` cache initialized in `main()` via `await OnboardingPreferences.init()`.
  - Configured `GoRouter` with synchronous redirect check: returning users accessing `/onboarding` with `OnboardingPreferences.isCompleted == true` are immediately forwarded to `/home`.
  - First-time users see `OnboardingLanguageScreen`, select their preferred language, and tapping "متابعة" persists `onboarding_completed: true` in SharedPreferences and updates SQLite `app_settings`.
  - Cold restarts on emulator (`NOOR_Test_Device`) launch directly to `HomeScreen` without flashing or resetting user state.
- **Verification Evidence:**
  - Full test suite passed (105/105 tests), including 6 dedicated tests in `test/features/onboarding/onboarding_startup_test.dart` validating first launch, completion navigation, cold restart bypass, RTL/LTR preference persistence, and corrupted state recovery.
  - Live Android 14 emulator verification confirmed returning user cold boot directly lands on Home while preserving bookmarks, last-read khatmah position, and prayer city selection.

---

## 6. Final Release Gate Determination

| Gate Criteria | Evaluation | Status |
| :--- | :--- | :--- |
| **Technical Code Quality** | 0 analyzer lints, 105/105 passing tests, 0 crashes on Android 14. | **PASS** |
| **Offline Data Integrity** | Full 114 Surahs, 6,236 Ayahs, SQLite schema validated. | **PASS** |
| **Core Persistence** | Multi-surah bookmarks and last-read position survive cold restarts. | **PASS** |
| **Startup Routing & UX** | First launch shows onboarding; subsequent launches open Home directly. | **PASS** |
| **Font & Arabic Licensing** | SIL OFL 1.1 bundled, Tanzil Hafs Arabic text verbatim & attributed. | **PASS** |
| **Transliteration Licensing** | Upstream `quran-json` is **CC BY-SA 4.0** with uncertified Tanzil lineage. | **FAIL (BLOCKED)** |
| **Translation Commercial Rights** | Saheeh International print copyright uncertified for commercial apps. | **FAIL (BLOCKED)** |
| **Audio CDN & Reciter Rights** | Uncontracted CDNs (`mp3quran.net`), Alafasy commercial rights uncertified. | **DEFERRED** |

### Release Recommendation:
### **`BLOCKED BY CONTENT RIGHTS`**

**Summary Justification:**
NOOR's engineering, test suite, and Android 14 execution are stable and production-grade. All functional and architectural requirements—including deterministic onboarding routing, multi-surah bookmarks, last-read tracking, and offline prayer calculations—are 100% verified with 105 passing tests. However, from an intellectual property and commercial liability perspective, the application cannot be commercially released in its current state without addressing the CC BY-SA ShareAlike transliteration dataset and securing legal clearance for third-party translations and audio streams.

*Legal Disclaimer: This document represents a software technical and copyright provenance audit based on source code and repository inspection. It does not constitute formal legal advice. A qualified intellectual property attorney should review third-party publishing agreements prior to commercial launch.*
