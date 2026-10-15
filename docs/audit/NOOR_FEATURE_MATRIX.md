# NOOR — Comprehensive Feature Matrix & Gap Analysis

**Date of Audit:** October 15, 2026  
**Auditor:** Senior Flutter Architect, Islamic Digital-Product Researcher & Product Strategist  
**Target Codebase:** `C:\noor3\noor-flutter-scaffold-fixed\noor`  
**Git Branch:** `remediation-master` (Clean working tree)  
**Verification Baseline:** Flutter 3.47.5 • Dart 3.13.4 • 133 Automated Tests (131 Passing, 2 Failing) • `flutter analyze` 0 issues  

---

## 1. Feature Status Classification Framework

Every audited feature is evaluated against empirical code and runtime evidence using these standardized statuses:

- **Verified working:** Implementation exists, code is wired, and meaningful behavior has been verified via passing tests and live inspection.
- **Implemented, partially verified:** Implementation exists and works in standard scenarios, but important boundary conditions, physical device behaviors, or platform dependencies remain unverified.
- **Implemented but defective:** The feature exists and is active, but contains an identifiable defect, logic error, or breaking test failure.
- **Partially implemented:** Some required architectural or UI components are present, but the feature is incomplete or displays placeholder screens.
- **Missing:** No meaningful implementation exists in the current codebase.
- **Not tested:** Code exists but lacks automated tests or physical device validation.
- **Blocked:** Verification depends on unavailable physical hardware, specialized credentials, or operating system restrictions.

### Priority Levels:
- **P0 — Critical:** Security, data integrity, religious-content correctness, major crashes, or critical existing test/functionality failures.
- **P1 — High:** Essential improvements to Quran reading, prayer reliability, offline access, accessibility, or core usability.
- **P2 — Medium:** Meaningful additions that improve daily usage, personalization, learning, or retention.
- **P3 — Optional:** Advanced or niche features with lower overall impact.

---

## 2. Comprehensive NOOR Feature Inventory & Audit

### Domain A: Qur'an Experience

| Feature & Capability | Current NOOR Status | Code Location / Symbols | Competitor Benchmark | Gap Analysis & Findings | Priority & Rationale | Dependencies & Risks |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **A1. Uthmani Arabic Text & Typography** | **Verified working** | `lib/core/theme/app_typography.dart`, `lib/features/quran/presentation/screens/quran_reader_screen.dart` | Matches Quran.com & Quran Majeed | Uses bundled `AmiriQuran-Regular.ttf` (SIL OFL 1.1) and Tanzil Hafs Uthmani text. Natural RTL right-alignment without distorted text justification. Canonical single-Basmala logic correctly suppresses duplicate in Ayah 1 of Surahs 2–114. | **P1 (Maintain)** | Depends on bundled fonts and `noor.sqlite`. Zero risk. |
| **A2. English Translation Layer** | **Verified working** | `lib/features/quran/presentation/screens/quran_reader_screen.dart`, `QuranRepository.getTranslationsForSurah` | Behind Quran.com (20+ translations) | Single translation: Mohammed Marmaduke Pickthall (1930). Public domain in Life+70 jurisdictions. Clean in-reader toggle. Lacks additional cleared translations (e.g. Yusuf Ali, French, Urdu, Indonesian). | **P2 (Enhance)** | Needs content rights clearance before adding any other translations. |
| **A3. Quran Latin Transliteration** | **Verified working** | `lib/data/services/quran_transliterator.dart`, `QuranTransliterator` | Rare in competitors (mostly paid) | Deterministic, rule-based ALA-LC phonetic transliteration engine operating directly on Uthmani diacritics. 100% offline, zero copyleft risk. Toggleable per verse. | **P1 (Maintain)** | Fully tested in `quran_transliterator_test.dart`. |
| **A4. Unified Quran Search** | **Implemented, partially verified** | `lib/features/quran/presentation/screens/quran_home_screen.dart`, `_onSearchChanged` | Behind Islam360 & Quran.com | Searches Surah names (AR/EN/number) and Ayah Arabic text via SQLite `LIKE`. **Gap:** Lacks Arabic letter normalization (e.g. searching `الله` vs `اللّه`, or `ا / أ / إ / آ`), lacks root search, and does not search within English translation text. | **P1 (High)** | SQL query performance on low-end devices. Requires FTS5 virtual table for instant search. |
| **A5. Reading Bookmarks & Multi-Surah Isolation** | **Verified working** | `lib/data/database/drift/tables/user_data_tables.dart` (`Bookmarks`), `bookmarksProvider` | Matches Quran.com & Pillars | Add/remove bookmarks with unique `contentId` (`quran:surah:ayah`). Persists in SQLite across cold reboots. Dedicated Bookmarks tab in Quran Home. | **P1 (Maintain)** | Tested in `bookmarks_and_last_read_test.dart`. |
| **A6. Last-Read Position Tracking** | **Verified working** | `QuranRepository.saveLastRead`, `lastReadAyahProvider`, `ContinueReadingCard` | Matches Quran.com | Debounced auto-save on scroll + explicit "Set as Last Read" button in Ayah bottom sheet. Restores directly to target Ayah on Home tap. | **P1 (Maintain)** | Tested in `app_boot_test.dart` and `home_screen_test.dart`. |
| **A7. Audio Recitation Playback** | **Implemented, partially verified** | `lib/services/audio/just_audio_playback_service.dart`, `QuranAudioController` | Behind Quran Majeed & Quran.com | Single Ayah recitation playback, floating audio player bar, play/pause controls. **Gap:** Gapless Surah-continuous auto-play across verses is fragile; relies on EveryAyah CDN URLs without formal redistribution agreement. | **P1 (High)** | Network failure handling, CDN rate limits, copyright of modern reciters. |
| **A8. Offline Reciter Downloads** | **Implemented, partially verified** | `lib/features/quran/presentation/screens/reciters_downloads_screen.dart`, `DefaultAudioProvider` | Matches Quran for Android | Allows downloading audio per Surah into local application storage (`noor_audio/`). Tracks downloaded bytes. **Gap:** Downloading full 114 Surahs on slow networks can cause timeout; lacks pause/resume queue and background download worker. | **P1 (High)** | File storage permissions, disk space exhaustion on lower-end devices. |
| **A9. Pronunciation Practice & Repetition** | **Verified working** | `quran_reader_screen.dart` (`_showPronunciationLearningModal`) | Unique hybrid (better than Tarteel free) | Bottom sheet with phonetic transliteration, repeat loops (1x, 3x, 5x, 10x), speed adjustment (0.75x slow, 1.0x normal), copy buttons. Highly valued by learners. | **P1 (Maintain)** | Fully offline once audio is downloaded. |
| **A10. Deterministic Hifz (Memorization) Mode** | **Missing** | N/A | Primary feature of Tarteel / Quran Majeed | **Gap:** NOOR has no verse-hiding test mode where users can test their memorization by hiding Arabic text and tapping to reveal words/verses. (Can be implemented deterministically without any AI). | **P2 (Medium)** | Low complexity, high spiritual value for students of Quran. |
| **A11. Mushaf Page-by-Page Reading View** | **Partially implemented** | `lib/core/widgets/page_boundary_divider.dart` | Standard in Quran.com & Quran for Android | NOOR uses a continuous verse-flow list with page boundary dividers. **Gap:** Lacks an authentic 15-line Madani Mushaf page view (matching physical printed Quran pages 1–604) preferred by memorizers. | **P2 (Medium)** | High UI complexity to render 15-line page layouts accurately. |

---

### Domain B: Prayer & Daily Worship

| Feature & Capability | Current NOOR Status | Code Location / Symbols | Competitor Benchmark | Gap Analysis & Findings | Priority & Rationale | Dependencies & Risks |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **B1. Prayer Time Calculation Engine** | **Verified working** | `lib/services/prayer/prayer_time_service.dart`, `adhan_dart: ^2.0.1` | Matches Pillars & Athan | Calculates 5 daily prayers + Sunrise offline using coordinates. Supports 7 calculation methods (MWL, Egyptian, Makkah, Karachi, ISNA, Dubai, Diyanet) and Shafi/Hanafi Asr madhhab. | **P1 (Maintain)** | Verified across 18 major global cities in `prayer_time_service_test.dart`. |
| **B2. Wall-Clock Timezone Calculation** | **Verified working** | `lib/services/prayer/prayer_time_service.dart`, `TimezoneService` | Better than adhan_dart defaults | Properly constructs local wall-clock dates in target city's IANA timezone, completely preventing the notorious 3-hour UTC offset bug. | **P0 (Critical)** | Preserves correct prayer schedules worldwide. |
| **B3. Location Engine & Fallback** | **Verified working** | `lib/services/location/location_service.dart`, `CityDatabase` | Matches Pillars | Explicit 3-state engine (GPS detected, Manual city selected, Unconfigured). Built-in database of 100+ major cities with verified coordinates. Avoids silent default to Makkah. | **P1 (Maintain)** | Tested in `location_service_test.dart`. |
| **B4. Rolling Multi-Day Notification Scheduling** | **Implemented, partially verified** | `lib/services/notifications/local_notification_service.dart` | Matches Pillars | Schedules prayer alerts 7 days ahead using `flutter_local_notifications`. Gracefully catches `exact_alarms_not_permitted` and falls back to inexact alarms. | **P1 (High)** | Android 14/15 exact alarm restrictions; battery optimization killing background schedule. |
| **B5. Dedicated Advanced Fajr Alarm** | **Implemented, partially verified** | `lib/features/prayer/presentation/widgets/fajr_alarm_card.dart`, `LocalNotificationService.scheduleFajrAlarm` | Rare (mostly standard notification) | High-urgency alarm channel with `AudioAttributesUsage.alarm`, priority max, full-screen intent, lead time offset (0–60 min), test preview button. **Gap:** Needs physical device verification under Doze mode and reboot. | **P1 (High)** | Android background restrictions, OEM battery savers (Xiaomi, Samsung, Huawei). |
| **B6. Qibla Compass with Geomagnetic Correction** | **Implemented but defective** | `lib/features/qibla/presentation/widgets/qibla_compass.dart`, `lib/features/qibla/presentation/screens/qibla_home_screen.dart` | Matches Pillars | Great circle bearing to Kaaba, NOAA WMM geomagnetic declination correction, low-pass filter to eliminate jitter, upright Kaaba badge. **Defect:** Standalone route `/qibla` in `QiblaHomeScreen` has hardcoded Makkah coordinates (`21.4225, 39.8262`) instead of watching `userLocationProvider`! | **P0 (Defect Fix)** | Fix is trivial: make `QiblaHomeScreen` a ConsumerWidget watching `userLocationProvider`. |
| **B7. Daily Worship Habit Tracker** | **Implemented, partially verified** | `lib/features/home/presentation/widgets/daily_worship_card.dart`, `WorshipTrackingRepository` | Matches Pillars | Checklist for 5 daily prayers + Morning/Evening Adhkar. Weekly (7d) and Monthly (30d) reflection stats. Zero gamification, 100% local privacy notice. **Gap:** Data stored as JSON in `SharedPreferences` instead of SQLite table. | **P1 (High)** | Migrate persistence to Drift SQLite table so it participates in migrations and backup. |
| **B8. Menstruation (Pause) Mode for Worship Tracking** | **Missing** | N/A | Key feature in Pillars & Athan | **Gap:** Female users who are excused from prayer during menstruation currently have their tracking drop to 0%, causing spiritual distress. Pillars' pause mode is the proven benchmark. | **P2 (Medium)** | Low complexity, immense theological and UX value. |
| **B9. Home-Screen & Lock-Screen Widgets** | **Missing** | N/A | Standard in Pillars, Athan, Muslim Pro | **Gap:** NOOR has no native Android AppWidget or iOS WidgetKit integration for quick glance at next prayer time and countdown on the home screen. | **P2 (Medium)** | Requires platform-specific code (Kotlin/Swift or `home_widget` package). |

---

### Domain C: Islamic Knowledge, Sunnah & Planning

| Feature & Capability | Current NOOR Status | Code Location / Symbols | Competitor Benchmark | Gap Analysis & Findings | Priority & Rationale | Dependencies & Risks |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **C1. Daily Sunnah Rotation & Reflection** | **Implemented but defective (Test Failure)** | `lib/data/repositories/daily_sunnah_repository.dart`, `lib/features/home/presentation/widgets/daily_sunnah_card.dart` | Unique to NOOR | 15 authentic Sunnah items with verified citations and practical benefits. Deterministic rotation based on calendar date. **Defect:** `test/features/home/home_screen_test.dart` has hardcoded string assertions that fail on any date other than Oct 12, 2026, causing 2 test failures in the suite! | **P0 (Defect Fix)** | In `home_screen_test.dart`, inject repository with fixed date or assert on dynamic daily item. |
| **C2. Khatmah Reading Plan Manager** | **Implemented, partially verified** | `lib/features/home/presentation/widgets/khatmah_card.dart`, `KhatmahRepository` | Matches Quran Majeed | Allows starting 30, 60, 90, 180, or 365-day Khatmahs. Calculates daily page targets, tracks progress, and links to Quran reader. **Gap:** Plan state stored in `SharedPreferences` instead of Drift `KhatmahProgress` table. | **P1 (High)** | Migrate to SQLite table `khatmah_progress`. |
| **C3. Authentic Hadith Hub** | **Implemented, partially verified** | `lib/features/hadith/presentation/screens/hadith_home_screen.dart` | Behind Islam360 (Sihah Sittah) | 20 authentic hadiths from Imam An-Nawawi's Forty Hadith with full Arabic text, English translation, and Bukhari/Muslim citations. **Gap:** Data is hardcoded in a static Dart list inside the widget; lacks structured SQLite database; only 20 hadith. | **P2 (Enhance)** | Needs structured database table and verified content import. |
| **C4. Remembrance (Adhkar) Hub** | **Implemented, partially verified** | `lib/features/adhkar/presentation/screens/adhkar_home_screen.dart` | Matches Islam360 & Athan | Categorized adhkar (Morning, Evening, Post-Prayer, Sleep, Waking) with transliteration, translation, target counts, and citations. **Gap:** Counters are transient (in-memory state resets when screen closes); content is hardcoded in Dart. | **P1 (High)** | Persist counts to SQLite and move content to database. |
| **C5. Digital Tasbeeh Counter** | **Verified working** | `lib/features/tasbeeh/presentation/screens/tasbeeh_home_screen.dart`, `SettingsRepository.setTasbeehCount` | Matches Islam360 & Athan | 5 traditional presets (SubhanAllah, Alhamdulillah, Allahu Akbar, Astaghfirullah, La ilaha illa Allah), tactile tap surface, haptic feedback, reset confirmation. Persisted in SQLite. | **P1 (Maintain)** | Fully tested in `settings_repository_test.dart`. |
| **C6. Islamic Hijri Calendar & Occasions** | **Partially implemented** | `lib/features/calendar/presentation/screens/calendar_home_screen.dart`, `HijriDate` | Behind Athan & Muslim Pro | Displays today's Hijri date and a list of 8 annual Islamic occasions. **Gap:** Lacks an interactive monthly calendar grid, prayer times overlay, and manual +/- 1-2 day crescent sighting adjustment. | **P2 (Enhance)** | Algorithmic tabular calendar needs Umm al-Qura alignment. |
| **C7. Asma ul Husna (99 Names of Allah)** | **Missing** | N/A | Standard in Quran Majeed & Muslim Pro | **Gap:** NOOR has no 99 Names of Allah feature with Arabic text, meanings, Quranic references, and recitation. | **P2 (Medium)** | Requires verified content database with explicit Quranic citations. |
| **C8. Zakat Calculator** | **Missing** | N/A | Common in IslamicFinder / Muslim Pro | **Gap:** NOOR has no deterministic Zakat calculator for wealth, gold, silver, and savings based on verified Nisab values. | **P3 (Optional)** | Low priority; calculation formulas must be strictly vetted according to Fiqh. |
| **C9. Good Deeds Tracker Screen** | **Partially implemented / Placeholder** | `lib/features/good_deeds/presentation/screens/good_deeds_home_screen.dart` | N/A | Currently displays `DevelopmentPlaceholderScreen`. | **P2 (Design or Consolidate)** | Evaluate whether to consolidate into Daily Worship or build dedicated feature. |
| **C10. Islamic Content Sharing Screen** | **Partially implemented / Placeholder** | `lib/features/sharing/presentation/screens/sharing_home_screen.dart` | Standard in Quran apps | Currently displays `DevelopmentPlaceholderScreen`. User demand exists for generating elegant verse cards with translation to share. | **P2 (Enhance)** | Render offscreen image widget of Ayah with Amiri typography and attribution. |

---

### Domain D: Product Quality, Privacy & Architecture

| Feature & Capability | Current NOOR Status | Code Location / Symbols | Competitor Benchmark | Gap Analysis & Findings | Priority & Rationale | Dependencies & Risks |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **D1. Strict Zero-AI Architecture** | **Verified working** | Entire codebase (Zero AI packages in `pubspec.yaml`) | Unique vs Muslim Pro & Tarteel | 100% deterministic code. Zero LLMs, zero chatbots, zero generative AI APIs. Complete theological safety. | **P0 (Absolute Rule)** | Non-negotiable constraint. |
| **D2. 100% Ad-Free & Free Policy** | **Verified working** | Entire codebase (0 ad SDKs, 0 tracking SDKs) | Matches Pillars & Quran for Android | Zero commercial banners, zero interstitials, zero paywalls. Preserves absolute dignity of prayer. | **P0 (Absolute Rule)** | Non-negotiable constraint. |
| **D3. 100% Offline-First Data Model** | **Verified working** | `lib/data/database/database_installer.dart`, `noor.sqlite` | Matches Quran for Android | Bundled seed database (2.5 MB) containing complete Quran Arabic text, metadata, and Pickthall translation. Works without any network. | **P0 (Maintain)** | Tested in `content_db_integration_test.dart`. |
| **D4. Local-Only Privacy Guarantee** | **Verified working** | Zero analytics, zero telemetric beacons | Far superior to Muslim Pro | No account creation, no email/phone collection, no cloud servers logging user location. All data stays on the user's physical phone. | **P0 (Maintain)** | Major competitive differentiator. |
| **D5. Android 14/15 Permission Health** | **Implemented but defective / High Risk** | `android/app/src/main/AndroidManifest.xml` | Standard compliance | Declares `USE_EXACT_ALARM` alongside `SCHEDULE_EXACT_ALARM`. Declares `android:usesCleartextTraffic="true"`. **Risk:** Google Play rejects apps with `USE_EXACT_ALARM` unless classified as alarm/clock apps. Cleartext traffic exposes unencrypted HTTP. | **P0 (Critical Fix)** | Replace `USE_EXACT_ALARM` with standard `SCHEDULE_EXACT_ALARM` user flow; set `usesCleartextTraffic="false"`. |
| **D6. User Data Backup & Migration Safety** | **Missing** | N/A | Quran.com supports export; Pillars supports sync | **Gap:** If a user switches phones or uninstalls NOOR, all bookmarks, reading progress, and worship history are lost. There is no encrypted local JSON/file export and import. | **P1 (High)** | Clean, safe file export/import preserving user ownership of their data. |
| **D7. Content Update Strategy for Existing Users** | **Implemented, partially verified / Architectural Risk** | `lib/data/database/database_installer.dart` | N/A | `DatabaseInstaller` currently never updates `noor.sqlite` if file exists on disk. If a future NOOR version updates the bundled seed database, existing users will never receive the update! | **P1 (High)** | Separate read-only content tables (`quran_ayahs`, `content_sources`) from user-writable tables (`bookmarks`, `settings`). |

---

## 3. High-Priority Gaps & Concrete Defect Summary

From the audit matrix above, four immediate defects/vulnerabilities must be addressed:

1. **Defect 1: Brittle Time-Dependent Test Failure in `home_screen_test.dart` (P0)**
   - *Evidence:* Running `flutter test --no-pub` fails 2 tests:
     `HomeScreen renders all 4 vertical card hierarchy sections in English`
     `HomeScreen renders correctly in Arabic locale`
   - *Cause:* Commit `849e66b` implemented dynamic daily Sunnah rotation based on calendar day difference from October 12, 2026. The test ran on October 15, 2026, where `getDailySunnah()` returned item #4, while the test asserted on the hardcoded string of item #1.
   - *Fix:* In `home_screen_test.dart`, provide a mocked/fixed repository returning item #1 or assert on the dynamic repository item.

2. **Defect 2: Hardcoded Makkah Coordinates in Standalone Qibla Route `/qibla` (P0)**
   - *Evidence:* In `lib/features/qibla/presentation/screens/qibla_home_screen.dart` lines 11–12:
     `this.latitude = 21.4225, this.longitude = 39.8262`.
   - *Impact:* When a user accesses `/qibla` directly (e.g. from app drawer or deep link), the compass calculates bearing from Makkah to Makkah rather than using the user's actual location.
   - *Fix:* Refactor `QiblaHomeScreen` to consume `userLocationProvider`.

3. **Defect 3: Google Play Policy Risk with `USE_EXACT_ALARM` & `usesCleartextTraffic` (P0)**
   - *Evidence:* `android/app/src/main/AndroidManifest.xml` lines 11 & 19.
   - *Impact:* Google Play rejects general apps declaring `USE_EXACT_ALARM` without qualifying as alarm clock apps. `usesCleartextTraffic="true"` violates Android security best practices.
   - *Fix:* Use `SCHEDULE_EXACT_ALARM` with runtime permission check; enforce HTTPS for all audio CDN endpoints and set `usesCleartextTraffic="false"`.

4. **Defect 4: Data Storage Fragmentation (SQLite vs SharedPreferences) (P1)**
   - *Evidence:* Bookmarks and settings live in Drift SQLite, while `WorshipTrackingRepository`, `KhatmahRepository`, and `DailySunnahRepository` live in `SharedPreferences`.
   - *Impact:* Backup/restore cannot be performed in a single transaction; schema migration cannot version worship history; risk of state desynchronization.
   - *Fix:* Consolidate all user persistence into Drift SQLite tables.
