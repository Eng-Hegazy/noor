# NOOR — Zero-AI Master Product Roadmap

**Date:** October 15, 2026  
**Auditor:** Senior Flutter Architect, Islamic Digital-Product Researcher & Product Strategist  
**Target Codebase:** `C:\noor3\noor-flutter-scaffold-fixed\noor`  
**Current Milestone:** Post-Audit Master Strategic Plan  
**Approval Status:** **AWAITING PRODUCT OWNER APPROVAL (DO NOT IMPLEMENT UNTIL CLEARED)**  

---

## 1. Product Vision & Non-Negotiable Guarantees

NOOR is engineered to become the world's most trusted, dignified, and reliable Islamic companion application. Its development is governed by five immutable core tenets:

1. **Strictly Zero-AI:** No LLMs, no chatbots, no synthetic religious interpretations, no AI SDKs, and no cloud AI APIs. Every Hadith, Ayah, translation, and calculation is deterministic, cited, and human-verified.
2. **Permanently Free & Ad-Free:** Zero commercial advertisements, zero banners, zero interstitial popups, zero sponsored links, and zero paywalls for religious content.
3. **Radical Privacy (100% Local-First):** Zero user accounts, zero phone/email collection, zero advertising telemetry, and zero location tracking. All worship habits, reading progress, and personal notes remain exclusively on the user's device.
4. **Preservation of Existing Work:** Every change must preserve working code, maintain backward database compatibility, and protect all user bookmarks, reading positions, and settings.
5. **Calm & Premium Spiritual UX:** Consistent with the established design identity:
   - Primary Teal: `#0E4749`
   - Antique Gold: `#C9A24B`
   - Warm Ivory: `#FAF8F4`
   - Deep Obsidian: `#0F1615`
   - High-contrast Amiri Quranic typography.

---

## 2. Strategic Strengths, Weaknesses, and Opportunities

### Current Strengths:
- **Clean Architecture Baseline:** Layered Riverpod state management, Drift SQLite, and GoRouter routing.
- **Solid Linguistic Foundation:** Flawless Arabic RTL support, Amiri typography, and localizations.
- **High-Integrity Quran:** Verbatim Tanzil Uthmani text (CC BY 3.0) and Marmaduke Pickthall (1930 Public Domain).
- **Accurate Astronomical Calculation:** Offline prayer times with local wall-clock timezone preservation.
- **Zero Static Lint Errors:** Clean Flutter analysis report (`flutter analyze` reports 0 issues).

### Critical Current Weaknesses:
1. **Broken Automated Test Baseline:** 2 failing tests in `home_screen_test.dart` caused by brittle calendar date expectations against the dynamic Sunnah rotation.
2. **Defective Standalone Route:** `/qibla` has hardcoded Makkah coordinates, ignoring the user's actual location.
3. **Data Storage Fragmentation:** User data is split between Drift SQLite and `SharedPreferences`, preventing unified backup and robust schema versioning.
4. **Placeholder Screens:** Good Deeds and Sharing screens currently render `DevelopmentPlaceholderScreen`.
5. **Unverified Audio CDN:** Relies on third-party EveryAyah CDN URLs without formal redistribution licenses.
6. **No Backup / Restore:** Users cannot export or transfer their bookmarks, reading history, or worship tracking.

---

## 3. Master Phased Roadmap

```mermaid
flowchart TD
    P0["Phase 0: Baseline Stabilization & Critical Defect Remediation (P0)"] --> P1["Phase 1: Persistence Consolidation & Data Safety (P1)"]
    P1 --> P2["Phase 2: Prayer, Alarm & Worship Hardening (P1)"]
    P2 --> P3["Phase 3: Quran Reading & Offline Audio Excellence (P1/P2)"]
    P3 --> P4["Phase 4: Islamic Knowledge & Planning Expansion (P2)"]
    P4 --> P5["Phase 5: Native Platform Polish & Widgets (P2/P3)"]
```

---

### Phase 0: Baseline Stabilization & Critical Defect Remediation
**Priority:** P0 (Critical)  
**Complexity:** Small (S) — Estimated 1–2 working days  
**Goal:** Restore 100% automated test pass rate, resolve platform compliance vulnerabilities, and fix confirmed navigation defects.

#### Work Packages:
1. **WP-0.1: Fix Time-Dependent Test Failure in `home_screen_test.dart`**
   - *Problem:* `testWidgets('renders all 4 vertical card hierarchy sections in English')` and the Arabic locale test fail because `DailySunnahRepository` deterministically rotates hadith based on the calendar day, whereas the test asserted on hardcoded strings from day 0.
   - *Remediation:* Provide an explicit `DailySunnahRepository` override in the test's `ProviderScope` returning a fixed date or assert dynamically against `DailySunnahRepository.verifiedCollection`.
   - *Target Baseline:* 133 / 133 automated tests passing (100%).
2. **WP-0.2: Fix Standalone Qibla Route (`/qibla`) Location Defect**
   - *Problem:* `QiblaHomeScreen` has hardcoded default parameters `latitude = 21.4225, longitude = 39.8262`.
   - *Remediation:* Convert `QiblaHomeScreen` to a `ConsumerWidget` that watches `userLocationProvider` and passes the actual user coordinates (or fallback city) into `QiblaCompass`.
3. **WP-0.3: Google Play Exact Alarm & Cleartext Traffic Compliance**
   - *Problem:* `android:usesCleartextTraffic="true"` and `android.permission.USE_EXACT_ALARM` in `AndroidManifest.xml` create security vulnerabilities and store policy rejection risks.
   - *Remediation:* Remove `USE_EXACT_ALARM` (retaining `SCHEDULE_EXACT_ALARM` with Android 14+ `canScheduleExactAlarms()` runtime checks); enforce HTTPS for all audio endpoints and set `usesCleartextTraffic="false"`.

#### Acceptance Criteria for Phase 0:
- [ ] `flutter analyze --no-pub` reports 0 issues.
- [ ] `flutter test --no-pub` passes 133 / 133 tests (100%).
- [ ] Navigating directly to `/qibla` computes bearing using active user coordinates.
- [ ] Android manifest is free of unapproved permissions and insecure cleartext flags.

---

### Phase 1: Architectural Data Safety & Persistence Consolidation
**Priority:** P1 (High)  
**Complexity:** Medium (M) — Estimated 3–5 working days  
**Goal:** Unify all user data into a single transactional SQLite database, establish safe schema migration versioning, and build local backup/restore.

#### Work Packages:
1. **WP-1.1: Schema Version 2 Drift Migration**
   - Migrate `DailyWorshipRecord` and `KhatmahPlan` from `SharedPreferences` to dedicated Drift SQLite tables (`daily_worship_records`, `khatmah_plans`).
   - Write non-destructive additive migration step `migration_001_to_002` in `lib/data/database/drift/migrations/`.
   - Migrate legacy SharedPreferences keys on first startup without data loss.
2. **WP-1.2: Seed Content vs. User Data Separation**
   - Separate pre-populated content (read-only: `QuranAyahs`, `Surahs`, `ContentSources`) from user data (`Bookmarks`, `KhatmahProgress`, `WorshipRecords`).
   - Enable future updates to the bundled seed database without risking user-generated records.
3. **WP-1.3: Encrypted Local Data Backup & Restore**
   - Implement local JSON export and import for all user bookmarks, reading history, worship records, and settings.
   - Zero cloud requirement; exports to standard `.json` file that user can save to device storage, email to themselves, or transfer across phones.

#### Acceptance Criteria for Phase 1:
- [ ] Database schema incremented to version 2 with automated Drift migration test.
- [ ] Existing SharedPreferences worship logs and Khatmah plans successfully migrated.
- [ ] User can export an encrypted/plain JSON backup and successfully restore it on a clean install.

---

### Phase 2: Core Worship, Prayer & Alarm Hardening
**Priority:** P1 (High)  
**Complexity:** Medium (M) — Estimated 3–4 working days  
**Goal:** Maximize reliability of prayer notifications and Fajr alarms across aggressive OEM battery managers; introduce theological empathy features.

#### Work Packages:
1. **WP-2.1: Background Alarm Hardening & Doze Recovery**
   - Integrate Android `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` diagnostics in Settings to guide users on Huawei, Xiaomi, and Samsung devices.
   - Re-schedule all alarms upon receiving `BOOT_COMPLETED` or `TIMEZONE_CHANGED` system broadcasts.
2. **WP-2.2: Menstruation (Pause) Mode for Daily Worship Tracking**
   - Introduce a discrete, respectful toggle in Worship Settings: "Excused Period / فترة الإعفاء الشرعي".
   - Pauses prayer tracking calculations and freezes streaks without marking prayers as missed or showing red warning indicators.
3. **WP-2.3: Persistent Adhkar Counters**
   - Persist tap counts for Morning, Evening, and Post-Prayer Adhkar in SQLite so counts are not wiped out when the screen is closed.
   - Add a subtle reset button and daily midnight auto-reset.

#### Acceptance Criteria for Phase 2:
- [ ] Scheduled alarms fire reliably on emulator after simulated reboot (`adb shell am broadcast -a android.intent.action.BOOT_COMPLETED`).
- [ ] Female users can toggle pause mode with zero streak penalties.
- [ ] Adhkar counters retain progress when navigating away from the screen.

---

### Phase 3: Quran Reading & Offline Audio Excellence
**Priority:** P1 / P2  
**Complexity:** Large (L) — Estimated 5–7 working days  
**Goal:** Deliver unified search, robust background audio downloads, and an offline memorization test mode.

#### Work Packages:
1. **WP-3.1: Unified Diacritic-Insensitive Quran Search (FTS5)**
   - Build a normalized search index in SQLite that matches Arabic text regardless of diacritics, tashkeel, or alif variants (`ا / أ / إ / آ / ى`).
   - Allow searching within English translation text simultaneously.
2. **WP-3.2: Robust Background Audio Download Manager**
   - Replace one-by-one HTTP downloads with a resilient download queue supporting pause, resume, cancellation, and retry.
   - Provide storage breakdown in Settings (e.g. "Sheikh Al-Husary: 120 MB downloaded — [Clear Cache]").
3. **WP-3.3: Deterministic Hifz (Memorization) Mode**
   - Add a "Memorization Mode" toggle in the Quran Reader.
   - Hides Arabic text of verses; tap on an Ayah to reveal it.
   - 100% deterministic, offline, and completely free of AI.

#### Acceptance Criteria for Phase 3:
- [ ] Searching "الله" or "الله" or "Allah" instantly displays matching Ayat and translations.
- [ ] Surah downloads survive network interruptions and resume seamlessly.
- [ ] Memorization mode allows hiding and revealing verses with zero network calls.

---

### Phase 4: Islamic Knowledge & Planning Expansion
**Priority:** P2 (Medium)  
**Complexity:** Medium (M) — Estimated 4–6 working days  
**Goal:** Upgrade Hadith, Calendar, and Sharing placeholders into fully realized, database-backed features.

#### Work Packages:
1. **WP-4.1: Structured Hadith Database Engine**
   - Move Hadith from static Dart lists into a dedicated SQLite table with full text search.
   - Expand to the full collection of Imam An-Nawawi's Forty Hadith + authentic selected daily Sunnahs.
2. **WP-4.2: Interactive Monthly Hijri Calendar Grid**
   - Replace static list in `CalendarHomeScreen` with an interactive 30-day monthly Hijri calendar grid.
   - Highlights: White Days (13, 14, 15), Friday prayers, Islamic holidays.
   - Include manual +/- 1–2 day crescent sighting adjustment in Settings.
3. **WP-4.3: Verse & Hadith Share Card Generator**
   - Replace placeholder `SharingHomeScreen` with an elegant verse card generator.
   - Allows users to select an Ayah or Hadith, choose a dignified background (Pine Teal, Warm Ivory, Obsidian), and export a beautiful high-resolution image to share.

#### Acceptance Criteria for Phase 4:
- [ ] Hadith screen supports instant offline search across Arabic and English.
- [ ] Hijri calendar renders a full interactive grid with crescent adjustment.
- [ ] Share feature generates an image card without third-party network services.

---

### Phase 5: Native Platform Polish & Widgets
**Priority:** P2 / P3  
**Complexity:** Large (L) — Estimated 4–5 working days  
**Goal:** Deliver modern home-screen widgets and final release hardening.

#### Work Packages:
1. **WP-5.1: Native Prayer Time Home-Screen Widgets**
   - Implement Android AppWidget and iOS WidgetKit widgets displaying current prayer, next prayer countdown, and Hijri date.
2. **WP-5.2: Release Build Audit & Multi-Device Verification**
   - Perform end-to-end verification on low-end Android devices (Android 8.0 through Android 15).
   - Verify zero regression in cold boot startup time (<1.2s on target devices).

---

## 4. Features Explicitly Deferred or Rejected

| Feature Proposal | Disposition | Rationale & Non-Negotiable Policy |
| :--- | :--- | :--- |
| **Generative AI Chatbots / Islamic Q&A** | **REJECTED PERMANENTLY** | Violates Non-Negotiable Tenet A. LLMs hallucinate fatwas and misquote Hadiths. |
| **Commercial Banner / Interstitial Ads** | **REJECTED PERMANENTLY** | Violates Non-Negotiable Tenet B. Destroys the sanctity of prayer. |
| **Cloud Accounts & Mandatory Login** | **REJECTED PERMANENTLY** | Violates Non-Negotiable Tenet B & C. Adds tracking, server costs, and privacy risks. |
| **Social Feeds & Video Streaming (Qalbox)** | **REJECTED** | Creates bloat and distraction; deviates from core worship utility. |
| **Living Reciters without Written Clearance** | **DEFERRED** | Must clear written legal redistribution rights before shipping Sheikh Mishary Alafasy audio. |
| **Gamified Streaks with Guilt Mechanics** | **REJECTED** | Worship is sacred (*ibadah*), not a commercial engagement metric. |

---

## 5. Recommended First Implementation Phase (Awaiting Approval)

### Proposed Immediate Step: **Phase 0 — Baseline Stabilization & Critical Defect Remediation**

**Why Phase 0 First?**
1. **Zero Technical Risk:** Phase 0 does not alter database schemas, does not add complex features, and does not destabilize existing user flows.
2. **Restores 100% Quality Baseline:** Fixes the brittle test assertion in `home_screen_test.dart`, restoring the automated test suite to 133/133 passing tests (100%).
3. **Fixes an Active Broken Feature:** Fixes the standalone `/qibla` route so users accessing the compass directly get accurate bearings from their real location instead of Makkah.
4. **Protects Store Launch:** Eliminates `USE_EXACT_ALARM` and `usesCleartextTraffic` compliance risks before store submission.

**Action Required:**  
**Wait for explicit Product Owner approval before modifying any code.**
