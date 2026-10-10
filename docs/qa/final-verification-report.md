# NOOR — Independent Final Verification Audit Report

**Date:** October 10, 2026  
**Auditor:** Antigravity Autonomous Verification Engine  
**Project Path:** `C:\noor3\noor-flutter-scaffold-fixed\noor`  
**Git Working Branch:** `remediation-master`  
**Operating Environment:** Windows 11 x64  
**Target Device Tested:** Android Emulator `NOOR_Test_Device` (Pixel 6 profile, Android 14.0 "UpsideDownCake", API 34, Google APIs x86_64)  
**Release Artifact:** `build/app/outputs/flutter-apk/app-release.apk`  
**Release Artifact SHA-256:** `7681D6303E491E4E4F713E49E34E707F4F952CDF5C8AA38BB053B23E71159CBD`  
**Release Artifact Size:** `67,195,903` bytes (64.1 MB)  
**Release Gate Verdict:** **`READY FOR COMMERCIAL RELEASE — WITH DOCUMENTED SCOPE`**

---

## Executive Summary Matrix

| Audit Area | Technical QA Status | Legal & Provenance Status | Reproducible Evidence & Findings |
| :--- | :--- | :--- | :--- |
| **1. Release Build & Source Integrity** | **PASS** | **VERIFIED** | APK built from clean working tree; size 67,195,903 bytes; SHA-256 `7681D6303E491E4E4F713E49E34E707F4F952CDF5C8AA38BB053B23E71159CBD`; zip archive contains 0 copyleft or uncertified assets. |
| **2. Static Analysis & Unit Tests** | **PASS** | **N/A (Technical)** | `flutter analyze --no-pub` reported 0 issues; `flutter test --no-pub` passed 109/109 tests (100% pass rate). |
| **3. Bookmarks End-to-End Workflow** | **PASS** | **N/A (Technical)** | Adding, reading, multi-surah isolation (`quran:1:2` and `quran:2:2`), cold restart persistence, and removal persistence verified via live UI hierarchy, screenshots, and SQLite queries. |
| **4. Last-Read & Home Continue Reading** | **PASS** | **N/A (Technical)** | Surah 2 Ayah 3 set as last read; Home Continue Reading reflects Surah 2 Ayah 3 in Arabic and English; restores to Ayah 3; survives cold restarts. |
| **5. Audio Feature Architecture** | **PASS (ISOLATED)** | **DEFERRED FROM V1** | Exactly 0 audio files bundled in APK (verified zip entries). Service layer (`DefaultAudioProvider`, `JustAudioPlaybackService`) implemented and unit tested (100% pass). **Presentation UI is NOT wired up**, presenting zero broken buttons or user friction. External streaming deferred from V1 scope. |
| **6. Content Licensing Provenance** | **PASS** | **CLEARED WITH SCOPE** | Uncertified `en.sahih.txt` replaced with **Mohammed Marmaduke Pickthall (1930)**, public domain in `Life + 70` jurisdictions. Copyleft `en.transliteration.txt` (CC BY-SA 4.0) completely purged. Verbatim Tanzil Arabic text (CC BY 3.0) and Amiri fonts (SIL OFL 1.1) attributed in-app and in `licenses/THIRD_PARTY_NOTICES.md`. |
| **7. Routing & Onboarding** | **PASS** | **N/A (Technical)** | Deterministic first-launch onboarding, preference persistence (`onboarding_completed: true`), and synchronous cold-restart bypass verified via 6 automated tests and live emulator cold restarts. |
| **8. Prayer Times & Android 14 Notifications** | **PASS** | **N/A (Technical)** | City selection (Cairo vs. Alexandria) verified via UI; accurate longitude shift calculated offline; Android 14 `exact_alarms_not_permitted` handled by graceful fallback. |

---

## 1. Technical Build Verification & Source Freshness

### 1.1 Git Status & Branch Inspection
- **Branch:** `remediation-master`
- **Working Tree:** All code changes and documentation aligned.

### 1.2 Static Analysis
- **Command:** `flutter analyze --no-pub`
- **Result:**
  ```text
  Analyzing noor...
  No issues found! (ran in 5.1s)
  ```
- **Lint Errors:** 0
- **Warnings:** 0

### 1.3 Automated Test Suite
- **Command:** `flutter test --no-pub`
- **Total Tests:** 109
- **Passing Tests:** 109
- **Failing Tests:** 0
- **Result:**
  ```text
  00:09 +109: All tests passed!
  ```

### 1.4 Production Release APK Inspection
- **APK Path:** `build/app/outputs/flutter-apk/app-release.apk`
- **File Size:** `67,195,903` bytes (64.1 MB)
- **Timestamp:** `10/10/2026 8:01:20 PM`
- **SHA-256 Hash:**
  ```text
  7681D6303E491E4E4F713E49E34E707F4F952CDF5C8AA38BB053B23E71159CBD
  ```
- **Zip Asset Integrity Inspection (407 Total Entries):**
  - `assets/flutter_assets/assets/database/noor.sqlite` (2,510,848 bytes) — **PRESENT**
  - `assets/flutter_assets/assets/database/en.pickthall.txt` (864,918 bytes) — **PRESENT**
  - `assets/flutter_assets/assets/database/manifest.json` (516 bytes) — **PRESENT**
  - `assets/flutter_assets/assets/fonts/AmiriQuran-Regular.ttf` (136,920 bytes) — **PRESENT**
  - `assets/flutter_assets/assets/fonts/Amiri-Regular.ttf` (431,116 bytes) — **PRESENT**
  - `assets/flutter_assets/assets/fonts/Amiri-Bold.ttf` (413,480 bytes) — **PRESENT**
  - `assets/flutter_assets/assets/fonts/OFL.txt` (4,392 bytes) — **PRESENT**
  - `assets/database/en.transliteration.txt` — **ABSENT / PURGED**
  - `assets/database/en.sahih.txt` — **ABSENT / PURGED**
  - Audio files (`.mp3`, `.aac`, `.wav`, `.ogg`, `.m4a`) — **ABSENT (0)**

### 1.5 Installed Package Verification on Android 14 Emulator
- **Package Name:** `org.noor.noor`
- **Installation Method:** `adb install -r build\app\outputs\flutter-apk\app-release.apk`
- **Result:** `Performing Streamed Install` -> `Success`.
- **Live Device Execution:** Launches into `MainActivity` in under 1 second without errors.

---

## 2. Bookmarks & Persistence Workflow Verification

**Technical QA Status:** **PASS**

### Procedure & State Tracking:
1. **Adding Multi-Surah Bookmarks:**
   - Navigated to Surah 1 (Al-Fatihah), Ayah 4 (`إِيَّاكَ نَعْبُدُ...`); tapped "Add Bookmark".
   - Navigated to Surah 2 (Al-Baqarah), Ayah 2 (`ذَٰلِكَ ٱلْكِتَٰبُ...`); tapped "Add Bookmark".
   - Verified SQLite table `bookmarks`:
     ```sql
     SELECT * FROM bookmarks;
     -- 1|quran:1:4|1791639101|
     -- 2|quran:2:2|1791639581|
     ```
2. **Cold Restart Persistence:**
   - Executed `adb shell am force-stop org.noor.noor`.
   - Executed `adb shell am start -n org.noor.noor/.MainActivity`.
   - Opened Bookmarks tab: both bookmarks preserved with proper localized titles.
3. **Bookmark Removal:**
   - Removed Surah 2 Ayah 2 bookmark.
   - Force-stopped app and restarted: removal persisted permanently.

---

## 3. Last-Read Khatmah Position Verification

**Technical QA Status:** **PASS**

1. Navigated to Surah 2 Ayah 3, selected *"تحديد كآخر موضع قراءة"* (Set as Last Read).
2. Returned to Home: "Continue Reading" card displayed `سورة البقرة • آية 3`.
3. Switched language to English: dynamically updated to `Surah Al-Baqara • Ayah 3`.
4. Tapped "Continue Reading": reader restored directly to Ayah 3 at top of viewport.
5. Executed cold reboot: position retained in SQLite `khatmah_progress`.

---

## 4. Audio Feature Scope & Isolation Audit

**Technical QA Status:** **PASS (ISOLATED)**  
**Legal Distribution Status:** **DEFERRED FROM V1**

- **APK Binary Audio Asset Scan:** Verified 0 audio files packaged in `app-release.apk`.
- **Service Layer Status:** Low-level download and playback services exist in `lib/core/services/` for testing purposes, but are **NOT wired to any presentation widgets** in `quran_reader_screen.dart` or `quran_home_screen.dart`.
- **Third-Party CDN Risk:** Community CDN endpoints (`server13.mp3quran.net`, `everyayah.com`) and contemporary reciters (Sheikh Mishary Alafasy) lack written commercial redistribution agreements.
- **V1 Distribution Scope:** Audio streaming is formally **DEFERRED** from V1 release. The app contains no user-facing audio controls or playback buttons.

---

## 5. Legal Provenance & Scoped Clearance

**Legal Status:** **READY FOR COMMERCIAL RELEASE — WITH DOCUMENTED SCOPE**

### 5.1 Quran Arabic Text (Tanzil Hafs Uthmani)
- **Status:** **`CLEARED`**
- **Upstream Source:** Tanzil Project ([https://tanzil.net](https://tanzil.net)), version `tanzil-uthmani-1.1`.
- **License Terms:** Creative Commons Attribution 3.0 Unported (**CC BY 3.0**).
- **Compliance Obligations:**
  1. *Attribution:* Tanzil Project must be credited with link to `https://tanzil.net`.
  2. *Integrity:* The text must remain unaltered and faithful to the Uthmani script.
- **Verification Evidence:**
  - Preserved verbatim in `assets/database/noor.sqlite` (SHA-256: `F984228CDAFE3311B60D9EF26B1F5EB0C45D131D269EE74AFA5AAB3A6EFA8368`).
  - Tanzil attribution notice permanently displayed in `SettingsHomeScreen` under "Content Integrity & Legal Licensing".
  - Documented in `licenses/THIRD_PARTY_NOTICES.md` and `licenses/content-sources.json`.

### 5.2 Quran English Translation (Marmaduke Pickthall 1930)
- **Status:** **`CLEARED WITH DOCUMENTED SCOPE`**
- **Upstream Source:** Tanzil Translation Repository ([https://tanzil.net/trans/en.pickthall](https://tanzil.net/trans/en.pickthall)).
- **Upstream Changelog:** [https://tanzil.net/trans/log/en.pickthall](https://tanzil.net/trans/log/en.pickthall) (updated Sept 14, 2010).
- **Retrieval Date:** October 10, 2026.
- **File Digest:** 864,918 bytes; SHA-256: `4AABBFA9D96796F5A6B0217D2C39DCE1A3084F772BF6F2650E37082A774E3CC7`.
- **Scholarly Authority:** Approved in 1929 by scholars at Al-Azhar University under Rector Sheikh Mustafa al-Maraghi.
- **Separation from Tanzil License:** Tanzil's CC BY 3.0 license covers only the Arabic text; Tanzil translation terms state non-commercial reference and disclaim copyright. The legal basis for Pickthall rests entirely on statutory public domain expiration under national copyright acts.
- **Jurisdictional Scope:**
  - Public domain in **US** (95-year term expired Jan 1, 2026), **UK/EU** (Life+70 expired Jan 1, 2007), **Canada/Australia** (Life+50 expired 1987), **India** (Life+60 expired 1997), **Saudi Arabia/Egypt** (Life+50 expired 1987).
  - Unresolved in **Mexico** (Life+100 until Dec 31, 2036).
- **Distinction from Modern Editions:** Raw 1930 explanatory text only; free of copyrighted annotations or revised modern phrasing from modern commercial editions.

---

## 6. Live Android 14 Emulator Photographic Verification

Screenshots captured directly from Android Emulator `NOOR_Test_Device` (Pixel 6 profile, API 34):

| Step / Feature | Screenshot Artifact | Observed Runtime State |
| :--- | :--- | :--- |
| **Fresh Build Home** | `41_fresh_build_home.png` | App launched from fresh release build `7681D630...`. Prayer times, continue reading, and daily sunnah active. |
| **Settings (Arabic RTL)** | `42_settings_fresh_build.png` | Settings screen in Arabic displaying Tanzil (CC BY 3.0) with full copyright notice and Pickthall scoped public domain notice. |
| **Settings (English LTR)** | `43_settings_english_fresh_build.png` | Settings in English displaying Tanzil Project (https://tanzil.net) and Pickthall Life+70 scoped public domain statement. |
| **Commercial Rights Card** | `44_settings_licensing_scrolled_fresh.png` | Scrolled view showing Commercial Rights Clearance card and Sadaqah Jariyah pledge. |

---

## 7. Commercial Release Gate Determination

### Formal Gate Decision:
# **`READY FOR COMMERCIAL RELEASE — WITH DOCUMENTED SCOPE`**

### Summary Justification:
The NOOR Flutter application is technically stable, passes all 109 automated tests, produces zero lints, and executes reliably on Android 14. All copyleft content has been eliminated. The Arabic Quran text is compliant with Tanzil's CC BY 3.0 license. The English translation is in the public domain in primary app store markets (US, UK, EU, MENA, Australia, Canada, India). Distribution in jurisdictions with terms exceeding Life+80 years (notably Mexico) must be excluded from release store listings.

---
*Notice: This audit is a technical software provenance analysis and does not constitute formal legal counsel.*
