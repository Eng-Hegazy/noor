# NOOR Remediation Plan & Execution Roadmap

**Target:** `C:\noor3\noor-flutter-scaffold-fixed\noor`  
**Base Commit:** `8dd43b1`  
**Branch:** `remediation-master`  
**Authority:** `docs/NOOR_MASTER_PRODUCT_AUDIT.md`, `docs/NOOR_UI_UX_DESIGN_PROPOSAL.md`, `docs/NOOR_UI_UX_DECISION_LOG.md`

---

## 1. Architectural Strategy & Phased Breakdown

### Phase 0: Religious & Functional Correctness (P0 Blockers)
1. **Prayer Time Calculation Engine**:
   - Establish a robust `TimezoneService` utilizing `package:timezone/data/latest.dart` and `package:timezone/timezone.dart`.
   - Maintain timezone metadata for all locations (GPS-detected and manually selected).
   - Ensure `PrayerSchedule` calculation converts all prayer times to the selected location's local time (`tz.TZDateTime`).
   - Standardize countdowns, home timeline card, and notification scheduling on the same unified model.
   - Comprehensive test suite validating Cairo, Makkah, London, and New York within ±1 minute.

2. **Location System Overhaul**:
   - Replace the binary fallback with three unambiguous states:
     - `LocationState.gps(UserLocation)`
     - `LocationState.manual(UserLocation)`
     - `LocationState.unconfigured()`
   - Build a searchable, offline global city repository covering 100+ major cities across 25+ Islamic countries and worldwide diasporas (Egypt, KSA, UAE, Qatar, Kuwait, Bahrain, Oman, Jordan, Palestine, Turkey, North Africa, UK, Europe, USA, Canada, Pakistan, India, Bangladesh, Indonesia, Malaysia).
   - Eliminate silent fallback to Makkah. Show dedicated prompt when unconfigured.

3. **Qibla Direction & Sensor Pipeline**:
   - Calculate Geodetic Great-Circle True Initial Bearing to Kaaba.
   - Implement continuous geomagnetic declination estimation to correct magnetic compass heading to True North.
   - Low-pass filter heading stream ($\alpha \approx 0.15$) to eliminate sensor jitter.
   - Handle proximity to Kaaba (< 1km) gracefully ("You are at the Holy Mosque in Makkah").
   - Ensure Qibla needle pointer and Kaaba badge maintain upright counter-rotation so text never renders upside down.
   - Add sensor calibration guide and magnetic accuracy indicator.

### Phase 1: Quran Reader Rebuild & Typography
4. **Basmala Presentation Boundary**:
   - Prevent duplicated Basmala.
   - For Surah 1 (Al-Fatiha): Basmala is Ayah 1.
   - For Surahs 2–114 (except 9): Render beautiful calligraphic header Basmala; strip redundant prepended Basmala from Ayah 1 display.
   - For Surah 9 (At-Tawbah): No Basmala in header or verse.

5. **Arabic Typography & Layout**:
   - Remove `TextAlign.justify` completely.
   - Use `TextAlign.right` with natural Uthmani letter spacing, generous line-height (2.2), and authentic margins.
   - Restrain decorative elements; preserve gold Rosette verse end markers.

6. **Font Asset Integration**:
   - Bundle verified `AmiriQuran-Regular.ttf` and `Amiri-Regular.ttf` under `assets/fonts/` with `OFL.txt` SIL 1.1 license.
   - Register fonts in `pubspec.yaml` with family `AmiriQuran` and `Amiri`.
   - Update `app_typography.dart` and `about` screen with exact verified licensing.

7. **Quran Translation Layer**:
   - Integrate verified Saheeh International English translation.
   - Enable user toggle between Arabic-only and Arabic + Translation.
   - Present translations in clean typographic hierarchy beneath Arabic verses.

8. **Quran Search & Navigation**:
   - Add real Ayah search querying SQLite database with Arabic text normalization.
   - Clean up RTL AppBar: eliminate duplicate chevrons; position back arrow correctly for RTL; add next/previous Surah controls at the bottom of the reading view.

### Phase 2: Content Foundation & Persistence
9. **Hadith Collection Integrity**:
   - Replace truncated 7 snippets with authentic, untruncated collections.
   - Provide the complete, unabridged Hadith Jibril (Islamic tenets, Iman, Ihsan).
   - Accurate scholarly references (Bukhari, Muslim, Tirmidhi, Abu Dawud).

10. **Adhkar Architecture**:
    - Expand categories: Morning, Evening, After Prayer, Before Sleep, Upon Waking.
    - Full authentic texts and repetition counts.
    - Remove copyright-infringing "Hisn al-Muslim" citations; use direct classical hadith references.

11. **Persistence of State**:
    - Persist Tasbeeh and Adhkar counts to Drift SQLite.
    - Switching tabs or restarting the app preserves counts without data loss.

### Phase 3: Localization, Polish & Accessibility
12. **Localization & RTL**:
    - Eliminate all hardcoded English strings in Settings, Tasbeeh, Prayer, Location, and Dialogs.
    - Fully verify Arabic typography and layout across all 11 core screens.

13. **Accessibility (WCAG AA)**:
    - Minimum 48x48dp touch targets on all interactive controls.
    - High contrast text ratios.
    - Clean semantic labels for screen readers.

### Phase 4: Verification & Physical QA
14. **Automated Testing Suite**:
    - Unit and widget tests for timezone, location states, Qibla math, Quran layout, and persistence.
15. **Release Build & Physical Device Testing**:
    - Build release APK (`flutter build apk --release`).
    - Install on Samsung Galaxy Note 8 (`SM-N950F`, Android 9).
    - Capture real screenshots of all 11 screens.
    - Compile `docs/NOOR_FINAL_REMEDIATION_REPORT.md`.
