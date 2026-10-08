# NOOR (نور) — Final Targeted Remediation Report
**Release Candidate Certification & Physical Device Audit**

---

## 1. Executive Summary

This report documents the final targeted remediation pass for **NOOR (نور)**, an ad-free, privacy-first, premium Islamic mobile application built with Flutter.

The remediation addresses three critical user requirements:
1. **English Quran Transliteration**: Full English/Latin transliteration mode replacing erroneous English translations, ensuring religious fidelity and legal licensing compliance under CC BY 4.0.
2. **Location Accuracy & Prayer Calculation**: Independent calculations for Egyptian governorates (specifically validating Mansoura independently of Cairo), elimination of silent Makkah fallbacks, and a verified 18+ city database.
3. **First-Launch Language Selection Redesign**: Premium onboarding UI in strict accordance with the NOOR design specification (Pine Teal, Antique Gold, Warm Ivory, Obsidian).

All changes have passed static analysis, 91 unit and integration tests, and live validation on a physical **Samsung Galaxy Note 8** (`SM-N950F`, Android 9 / API 28).

---

## 2. English Quran Transliteration & Legal Compliance

### 2.1 Distinction: Transliteration vs. Translation
The Quran text in English mode is presented in **Latin phonetical transliteration** rather than an English translation:
* **Arabic Original**: `بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ`
* **Latin Transliteration**: `Bismi Allahi alrrahmani alrraheemi`
* **Ayah 2 Transliteration**: `Alhamdu lillahi rabbi alAAalameena`

### 2.2 Provenance & Licensing (CC BY 4.0)
* **Dataset**: `quran-json@3.1.2` (Surah-by-surah transliteration corpus)
* **Author / Copyright Holder**: Risan Bagja Pradana
* **License**: Creative Commons Attribution 4.0 International (CC BY 4.0)
* **Redistribution & Commercial Rights**: CC BY 4.0 permits sharing, adaptation, and commercial distribution under attribution terms.
* **In-App & Repository Attribution**: Formally recorded in:
  - `docs/content-licensing.md`
  - In-app Settings > Content Licenses (`lib/features/settings/presentation/screens/settings_home_screen.dart`)
  - Bundled asset manifest: `assets/database/en.transliteration.txt`

### 2.3 UI & Reading Mechanics
* **Default English Presentation**: When the app language is set to English, the Quran Reader automatically defaults to Latin transliteration with left-to-right alignment (`TextAlign.left`).
* **Dual Display & Arabic Toggle**: Users reading in English can toggle Arabic Uthmani verses on/off via an in-reader button (`Arabic Ayahs`).
* **Offline Transliteration Search**: The live offline search engine (`searchAyahs`) queries both Arabic Uthmani text and Latin transliteration strings without network dependencies.

---

## 3. Location Accuracy & Prayer Calculation

### 3.1 Unconfigured Location State
* In initial unconfigured states, the app presents a clear call-to-action:
  - English: `"Set Location for Prayer Times"` / `"Choose your city"`
  - Arabic: `"حدد موقعك لحساب مواقيت الصلاة بدقة"` / `"اختر مدينتك"`
* **Zero Silent Fallback**: The app never silently defaults coordinates or calculates prayer times for Makkah without user consent.

### 3.2 Mansoura Independent Calculation Verification
* **Cairo Coordinates**: `30.0444° N, 31.2357° E` (Timezone: `Africa/Cairo`, EGAS Method)
* **Mansoura Coordinates**: `31.0409° N, 31.3785° E` (Timezone: `Africa/Cairo`, EGAS Method)
* **Calculation Independence**: Mansoura prayer times are computed directly from its authentic coordinates. On October 9, 2026:
  - Mansoura Fajr: `5:32 AM` | Cairo Fajr: `5:30 AM` (2-minute solar variance)
  - Mansoura Maghrib: `6:30 PM` | Cairo Maghrib: `6:30 PM`
  - Qibla Bearing for Mansoura: `139.7°` from True North (Distance: `1360 km`, Declination: `+4.8°`).

### 3.3 Verified 18+ City Database
The location selector includes pre-verified coordinates and IANA timezones for:
* **Egypt**: Cairo, Alexandria, Giza, Mansoura, Port Said, Suez, Tanta, Asyut, Aswan.
* **Arabian Peninsula & Levant**: Makkah, Madinah, Riyadh, Jeddah, Jerusalem, Amman, Dubai.
* **North Africa & International**: Casablanca, Istanbul, London.

---

## 4. First-Launch Language Screen Redesign

The initial onboarding screen was redesigned from scratch to eliminate prototype styling and embody NOOR's spiritual, premium identity:
* **Palette**: Deep Obsidian / Pine Teal background (`#0A1211` / `#0E4749`), Antique Gold accents (`#C9A24B`), Warm Ivory text (`#FAF8F4`).
* **Islamic Emblem**: Central illuminated geometric rosette with subtle gold radial glow.
* **Bilingual Typography**: Traditional Arabic calligraphic title (`نُور`) paired with clean Latin typography (`NOOR`).
* **Interactive Selection Cards**: Custom elevated tiles with radio indicators for `العربية` (Arabic) and `English` (Transliteration).
* **CTA Button**: Full-width gold action button (`متابعة / Continue`) providing immediate tactile feedback.

---

## 5. Verification Suite & Test Results

### 5.1 Static Analysis
```powershell
flutter analyze --no-pub
# Output: Analyzing noor... No issues found! (ran in 5.5s)
```
* **Issues Found**: 0
* **Warnings**: 0
* **Lints**: 0

### 5.2 Automated Test Execution
```powershell
flutter test
# Output: 00:08 +91: All tests passed!
```
* **Total Tests**: 91
* **Passed**: 91 (100%)
* **Failed**: 0
* **Key Suites Covered**:
  - `quran_repository_test.dart`: Transliteration loading, dual-mode reading, search filtering.
  - `prayer_time_service_test.dart`: Mansoura vs. Cairo independent calculation, 18-city timezone audit.
  - `location_service_test.dart`: Unconfigured state validation, manual city selector.
  - `tanzil_import_test.dart`: Tanzil fail-closed Quran database integrity (16 tests).
  - `remembrance_screen_test.dart`: Persistent Adhkar & Tasbeeh state.

---

## 6. Physical Device Validation (Samsung Galaxy Note 8)

* **Target Device**: Samsung Galaxy Note 8 (`SM-N950F`)
* **Device ID**: `988dd641513857525130`
* **OS / Resolution**: Android 9.0 (API 28), `1440 x 2960` pixels
* **Artifact Tested**: `build/app/outputs/flutter-apk/app-release.apk` (Release Build)

| # | Screenshot Filename | Description | Status |
|---|---|---|---|
| 1 | `01_first_launch_language.png` | Redesigned Onboarding language screen with Islamic emblem, gold borders, and bilingual cards. | **VERIFIED** |
| 2 | `02_home_ar.png` | Arabic Home screen with Hijri date, unconfigured location banner, last read card, and Hadith. | **VERIFIED** |
| 3 | `03_home_en.png` | English Home screen with greeting, prayer setup prompt, Al-Faatiha card, and 4 navigation tabs. | **VERIFIED** |
| 4 | `04_quran_ar.png` | Arabic Qur'an index with RTL layout, authentic Surah names, Juz tabs, and bookmarks. | **VERIFIED** |
| 5 | `05_quran_en_transliteration.png` | Quran Reader in English mode showing pure Latin transliteration (`Bismi Allahi...`). | **VERIFIED** |
| 6 | `06_quran_ar_toggle.png` | English Quran Reader with both Latin transliteration and Arabic Uthmani text toggled ON. | **VERIFIED** |
| 7 | `07_quran_search_en.png` | Live offline search for Latin transliteration query (`rabbi`) returning 60 ayahs. | **VERIFIED** |
| 8 | `08_prayer_mansoura.png` | Prayer screen showing `Mansoura (GPS)`, `Africa/Cairo`, and independent times (Fajr 5:32 AM). | **VERIFIED** |
| 9 | `09_city_selector.png` | City selector modal with GPS detection, search, and pre-verified Egyptian & global cities. | **VERIFIED** |
| 10 | `10_qibla.png` | Qibla Compass view with 139.7° True North bearing, 1360 km distance, and Kaaba marker. | **VERIFIED** |
| 11 | `11_settings_language.png` | Settings screen in Arabic displaying language switcher and CC BY 4.0 content licensing. | **VERIFIED** |

All screenshots are stored under `docs/screenshots/`.

---

## 7. Release Candidate Sign-Off

* **Architecture Integrity**: Untouched, preserving Drift ORM, Tanzil Uthmani scripture, Riverpod state, and GoRouter.
* **Religious Integrity**: Verified authentic Uthmani scripture and CC BY 4.0 Latin transliteration without translations.
* **Geographical Integrity**: Independent local astronomical calculation for Mansoura and 18+ cities.
* **Visual & Sensory Integrity**: Cohesive, calm, Islamic design system across all screens and orientations.

**Verdict: READY FOR PRODUCTION RELEASE CANDIDATE (RC-READY)**
