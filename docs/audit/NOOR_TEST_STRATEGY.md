# NOOR — Test Strategy, Quality Assurance & Verification Plan

**Date:** October 15, 2026  
**Auditor:** Senior QA Engineer & Flutter Architect  
**Target Codebase:** `C:\noor3\noor-flutter-scaffold-fixed\noor`  
**Execution Environment:** Windows 11 x64 • Flutter 3.47.5 • Dart 3.13.4  
**Current Test Execution Status:** 133 Tests Executed (131 Passing, 2 Failing) • `flutter analyze` 0 Issues  

---

## 1. Quality Baseline & Empirical Audit

### 1.1 Static Analysis Baseline
- **Command:** `flutter analyze --no-pub`
- **Result:**
  ```text
  Analyzing noor...
  No issues found! (ran in 56.7s)
  ```
- **Lint Errors:** 0
- **Warnings / Hints:** 0
- **Assessment:** Static code cleanliness is verified. Strict rules in `analysis_options.yaml` (including `flutter_lints 4.0.0`) are fully respected across `lib/` and `test/`.

### 1.2 Automated Test Suite Baseline
- **Command:** `flutter test --no-pub`
- **Total Tests Discovered & Executed:** 133 tests across 31 test files.
- **Passing Tests:** 131 tests (98.5%).
- **Failing Tests:** 2 tests (1.5%).
- **Test Execution Time:** ~10 seconds.

### 1.3 Forensic Diagnosis of the 2 Failing Tests
Both test failures occur in a single test file: `test/features/home/home_screen_test.dart`.

```text
Failing tests:
  C:/noor3/noor-flutter-scaffold-fixed/noor/test/features/home/home_screen_test.dart: HomeScreen renders all 4 vertical card hierarchy sections in English
  C:/noor3/noor-flutter-scaffold-fixed/noor/test/features/home/home_screen_test.dart: HomeScreen renders correctly in Arabic locale
```

#### Root Cause Analysis:
1. **The Code:** Commit `849e66b` implemented dynamic daily Sunnah rotation in `DailySunnahRepository.getDailySunnah()` based on days elapsed since October 12, 2026:
   ```dart
   final startOfTime = DateTime(2026, 10, 12);
   final dayIndex = targetDay.difference(startOfTime).inDays;
   final index = (dayIndex.abs()) % verifiedCollection.length;
   return verifiedCollection[index];
   ```
2. **The Test Defect:** In `home_screen_test.dart`, the test widget was mounted with the real system clock `DateTime.now()` on October 15, 2026 (`dayIndex = 3`), returning Hadith #4:
   *"Whoever believes in Allah and the Last Day should speak good or remain silent."*  
   However, lines 66 and 95 of `home_screen_test.dart` contained brittle, hardcoded string expectations for Hadith #1:
   ```dart
   expect(find.text('Smiling in the face of your brother is an act of charity.'), findsOneWidget);
   ```
3. **Verdict:** This is a classic test-authoring defect (time-dependent test fragility), not a functional regression in the application code.
4. **Remediation Plan:** When Phase 0 begins, inject a mock/fixed repository in `home_screen_test.dart` or assert against the dynamically calculated daily item, restoring 133/133 passing tests.

---

## 2. Test Coverage Inventory by Feature Domain

| Test File | Category | Tests | Status | Scope & Behaviors Covered |
| :--- | :--- | :---: | :---: | :--- |
| `test/app_boot_test.dart` | Boot & Integration | 1 | PASS | Clean application boot without crashes; onboarding routing check. |
| `test/core/accessibility/accessible_tap_target_test.dart` | Accessibility | 2 | PASS | 48x48dp minimum touch targets; semantic labeling. |
| `test/core/localization/rtl_ltr_test.dart` | Localization | 2 | PASS | Directionality switching between Arabic (RTL) and English (LTR). |
| `test/core/navigation/app_shell_test.dart` | Navigation | 3 | PASS | 4-tab bottom navigation shell switching and state preservation. |
| `test/core/routing/app_router_test.dart` | Routing | 3 | PASS | Deep links, onboarding redirects, and error route recovery. |
| `test/core/theme/app_theme_test.dart` | UI / Theming | 3 | PASS | Color palette validation, typography hierarchy, contrast ratios. |
| `test/core/widgets/ayah_rosette_test.dart` | UI Component | 2 | PASS | Quranic verse rosette numbering and Arabic digit rendering. |
| `test/data/database/database_installer_test.dart` | Data Persistence | 4 | PASS | Pre-bundled SQLite installation, atomic renaming, checksum verification. |
| `test/data/database/noor_database_test.dart` | Drift Database | 4 | PASS | Foreign key enforcement, table schema constraints, CRUD operations. |
| `test/data/repositories/content_licensing_verification_test.dart` | Licensing / QA | 4 | PASS | Tanzil CC BY 3.0 attribution in-app; Pickthall public domain verification. |
| `test/data/repositories/daily_sunnah_repository_test.dart` | Sunnah Logic | 3 | PASS | Deterministic rotation with explicit dates; reflection persistence. |
| `test/data/repositories/khatmah_repository_test.dart` | Khatmah Logic | 4 | PASS | Target duration calculations, page incrementing, SharedPreferences persistence. |
| `test/data/repositories/quran_repository_test.dart` | Quran Data | 6 | PASS | Surah retrieval (1..114), Ayah sequencing, translation queries. |
| `test/data/repositories/settings_repository_test.dart` | Settings Data | 4 | PASS | App settings and Tasbeeh counter persistence in SQLite. |
| `test/data/repositories/worship_tracking_repository_test.dart` | Worship Logic | 4 | PASS | 5-prayer logging, 7-day and 30-day statistics calculations. |
| `test/data/services/quran_transliterator_test.dart` | Algorithmic Service | 6 | PASS | Deterministic rule-based transliteration across short and complex Ayat. |
| `test/features/adhkar/remembrance_screen_test.dart` | Widget UI | 3 | PASS | Category chips, dhikr counters, transliteration display. |
| `test/features/home/home_screen_test.dart` | Widget UI | 3 | **FAIL (2)** | **2 failures:** Brittle Sunnah string assertions on non-zero dates. |
| `test/features/onboarding/onboarding_startup_test.dart` | Onboarding | 6 | PASS | First-launch language selection; synchronous bypass on cold restart. |
| `test/features/prayer/prayer_screen_test.dart` | Prayer UI | 4 | PASS | 5 prayer time display, countdown timer, GPS detection states. |
| `test/features/quran/bookmarks_and_last_read_test.dart` | Quran UI | 4 | PASS | Multi-surah bookmarks, last-read positioning, cold restart retention. |
| `test/features/quran/quran_audio_controller_test.dart` | Audio Controller | 4 | PASS | Play, pause, speed adjustment (0.75x), repeat counter state. |
| `test/features/quran/quran_screen_test.dart` | Quran Reader | 4 | PASS | Reader scrolling, transliteration toggle, font size dialog. |
| `test/features/settings/settings_screen_test.dart` | Settings UI | 4 | PASS | Calculation method dialog, Asr madhhab picker, licensing card. |
| `test/integration/content_db_integration_test.dart` | Integration | 4 | PASS | Seed database integrity (6,236 Ayat), Uthmani text verification. |
| `test/services/audio/default_audio_provider_test.dart` | Audio Service | 3 | PASS | Reciter list retrieval, mock download execution, file path mapping. |
| `test/services/calendar/hijri_date_test.dart` | Calendar Service | 3 | PASS | Algorithmic Gregorian-to-Hijri conversion, month naming. |
| `test/services/location/location_service_test.dart` | Location Service | 3 | PASS | 18 preset cities, unconfigured state behavior, GPS error mapping. |
| `test/services/notifications/notification_service_test.dart` | Notifications | 4 | PASS | Mock scheduled notifications, Fajr alarm config, prayer channel IDs. |
| `test/services/prayer/prayer_time_service_test.dart` | Prayer Calculation | 6 | PASS | Wall-clock Cairo test, Makkah schedule, 18 global cities check. |
| `test/tool/content_import/tanzil_import_test.dart` | Content Pipeline | 16 | PASS | Tanzil parser, validator, fail-closed database generator. |

---

## 3. Categorized Evidence Hierarchy

Test claims must be strictly segregated by the evidentiary environment in which they were collected:

```text
[Layer 1: Automated Unit/Widget Tests] -> [Layer 2: Local Emulator (Android 14 API 34)] -> [Layer 3: Physical Device Matrix]
```

### 3.1 Automated Test Evidence (Pass: 131 / 133)
- Verifies business logic, repository algorithms, Drift database constraints, transliteration rules, and UI widget layout in headless simulated frames.

### 3.2 Emulator Evidence (Android 14 API 34 — Pixel 6)
- **Release Build Verification:** APK built from clean tree (`7681D630...`, 64.1 MB).
- **Cold Boot & Routing:** Verified first-launch language picker -> Home screen -> Cold restart bypass in <1 second.
- **Bookmarks & Last Read:** Verified bookmarking across Surah 1 and Surah 2, cold reboot retention via `adb shell am force-stop`, and Home continue reading resumption.
- **21 Photographic Artifacts:** Captured and archived in `docs/qa/emulator/` (screenshots `01_app_launch_home.png` through `21_reader_from_continue_reading.png`).

### 3.3 Physical-Device Evidence (Pending / Blocked in Audit Phase)
- Certain behaviors **CANNOT** be proven by unit tests or emulators:
  - Exact alarm delivery during Android Deep Doze mode.
  - Lock-screen audio service notification controls on custom OEM skins (OneUI, MIUI/HyperOS, EMUI).
  - Background audio playback while screen is off and CPU is sleeping.
  - Magnetometer sensor jitter and calibration on real hardware.
- **Policy Rule:** Never claim physical device verification has passed until executed on actual physical hardware.

---

## 4. Physical-Device Alarm & Notification Verification Matrix

A button that triggers an immediate test notification does **not** prove that scheduled alarms work. The following 9-point verification matrix is required for all production releases:

| Test Scenario | Verification Condition | Expected Result | Testing Method |
| :--- | :--- | :--- | :--- |
| **TC-ALARM-01** | App in Foreground | Alarm banner appears with sound and vibration at scheduled minute. | Schedule alarm for +2 min; keep app open. |
| **TC-ALARM-02** | App in Background | Notification drawer shows alarm; audio plays. | Schedule for +3 min; press Home button. |
| **TC-ALARM-03** | Device Screen Locked | Screen wakes up or full-screen intent triggers; alarm sound plays until dismissed. | Schedule for +5 min; lock device. |
| **TC-ALARM-04** | Device Reboot Recovery | Alarms are re-scheduled after device reboot. | Schedule alarm; reboot device (`adb reboot`); wait for trigger. |
| **TC-ALARM-05** | Deep Doze Mode (Battery Idle) | Alarm wakes device from Android Doze. | Execute `adb shell dumpsys deviceidle force-idle`; verify alarm fires on time. |
| **TC-ALARM-06** | Notification Permission Revoked | App detects missing permission and prompts user without crashing. | Revoke POST_NOTIFICATIONS in system settings; trigger schedule. |
| **TC-ALARM-07** | Timezone / Clock Shift | Alarms recalculate accurately if timezone shifts (e.g. travel). | Shift device timezone manually; verify schedule reflects new wall-clock. |
| **TC-ALARM-08** | Calculation Method Changed | Previous schedules cancelled and replaced with new prayer times. | Switch method from MWL to Egyptian; verify 7-day schedule updated. |
| **TC-ALARM-09** | OEM Aggressive Battery Killing | User guided to disable battery optimization on Xiaomi/Samsung. | Check settings diagnostics on physical OEM device. |

---

## 5. Regression Testing & Definition of Done

For every future code change or bug fix in NOOR, the following Definition of Done (DoD) is mandatory:

1. **Zero Static Analysis Issues:** `flutter analyze --no-pub` must report 0 issues.
2. **100% Automated Test Pass Rate:** `flutter test --no-pub` must pass all tests without failures.
3. **Regression Test Added:** Any defect fixed must be accompanied by an automated test that fails prior to the fix and passes afterward.
4. **Data Safety Assured:** No schema migration may drop tables or delete existing user data without backward-compatible migration steps.
5. **No AI Introduced:** Verify zero imports of LLM, AI, or generative packages in `pubspec.yaml`.
6. **Zero Commercial Ads:** Verify zero advertising SDKs or tracking pixels.
7. **Release Binary Inspected:** Release APK scanned to ensure 0 audio files and 0 copyleft licenses are bundled in the package.
