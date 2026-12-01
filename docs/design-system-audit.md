# NOOR (نور) — Comprehensive Design System Audit & UI/UX Inventory

**Auditor:** Senior Product Designer, Design Systems Architect, Flutter UI/UX & QA Engineer  
**Date:** October 18, 2026  
**Repository Location:** `c:\noor3\noor-flutter-scaffold-fixed\noor`  
**Package:** `org.noor.noor` (Version `0.1.0+1`)  
**Target Environment:** Flutter 3.47.5 / Dart 3.13.4 (iOS & Android)  

---

## 1. Executive Summary

NOOR is a free, global, offline-first Islamic companion application with zero advertising, zero subscription walls, zero user tracking, and strictly zero AI integration. Following rapid feature development—including offline prayer calculation, audio recitation streaming and caching, Forty Hadith collection, comprehensive Adhkar with HadeethEnc scholarly verification, Ramadan/Fasting hubs, Qada tracking, and museum-grade share card generation—the UI has accumulated design drift and visual inconsistencies.

This audit systematically evaluates all **24 feature screens, 2 app-level error/recovery screens, navigation shell, and core reusable widgets** across the entire codebase to establish a unified, production-quality design system adhering to NOOR's approved **Parchment & Pine** design language.

---

## 2. Baseline Status Before Refactoring

Prior to initiating any refactoring or design system changes, the repository was audited using the standard automated checks:
- **`flutter analyze lib test --no-pub`**: **0 issues found** across `lib/` and `test/`.
- **`flutter test --no-pub`**: **391 passing tests** across 67 test files (100% pass rate, exit code 0).
- **Git Status**: Pre-existing modifications and untracked licensing verification tools preserved without destructive git operations.

---

## 3. Complete Screen & Component Inventory

| Screen / Component | Route / Location | Primary Purpose | Current Visual Pattern | Identified Usability / Consistency Issues | States Handled | Priority |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| **AppShell & Navigation** | `lib/core/navigation/app_shell.dart` | 4-tab bottom navigation (`Home`, `Qur'an`, `Prayer`, `Remembrance`) | Material 3 `NavigationBar` with subtle top border | Clean; requires explicit indicator styling and dark mode contrast check | Normal, Selected | **P2** |
| **NoorAppBar** | `lib/core/navigation/app_shell.dart` | Top app bar with brand emblem and persistent settings action (`⚙`) | Transparent AppBar with foreground text | Not utilized consistently across reference screens (`AppBar` used instead) | Normal, Back/Close | **P1** |
| **OnboardingLanguageScreen** | `/onboarding` (`lib/features/settings/presentation/screens/onboarding_language_screen.dart`) | First-launch language selection (Arabic / English) | Emblem hero with selection cards and CTA | Uses custom shadow and container styling instead of unified `AppCard` | Normal, Selected | **P2** |
| **HomeScreen** | `/home` (`lib/features/home/presentation/screens/home_screen.dart`) | Main sanctuary view: Prayer timeline, reading resume, daily Sunnah, quick actions | Custom scrollable column with card customization bottom sheet | Quick action circles and Knowledge Hub cards use inline styling with manual alpha values | Loading, Success, Error | **P1** |
| **PrayerTimelineCard** | `lib/features/home/presentation/widgets/prayer_timeline_card.dart` | 5-point linear prayer timeline with countdown | `AppCard` with dots and badge | Dot styling has inline colors; unconfigured state card could use unified banner | Configured, Unconfigured | **P2** |
| **ContinueReadingCard** | `lib/features/home/presentation/widgets/continue_reading_card.dart` | 1-tap resume to last-read verse or Khatmah | `AppCard` with `AyahRosette` | Clean; badge uses ad-hoc container styling | Data, Loading, Fallback | **P2** |
| **DailySunnahCard** | `lib/features/home/presentation/widgets/daily_sunnah_card.dart` | Hadith reflection of the day with bookmark/share | `AppCard` with action buttons | Draggable bottom sheet uses raw drag handle and border styling | Loaded, Reflected, Modal | **P2** |
| **QuranHomeScreen** | `/quran` (`lib/features/quran/presentation/screens/quran_home_screen.dart`) | Surah list, Juz list, Bookmarks, and Notes tabs with instant offline search | `TabBar` with list views and search `TextField` | Search field uses ad-hoc `InputDecoration`; empty search results use inline `Column` instead of `AppStateWidget.empty` | Loading, Search Active, Empty | **P1** |
| **QuranReaderScreen** | `/quran/reader` (`lib/features/quran/presentation/screens/quran_reader_screen.dart`) | Accessible Verse-Flow Quran reading with Uthmani script and audio sync | Single-column verse stream with page boundary dividers | Highly specialized; uses raw inline styles for ayah action sheets and translation badges | Loading, Reading, Focused, Audio | **P1** |
| **RecitersDownloadsScreen** | `/reciters` (`lib/features/quran/presentation/screens/reciters_downloads_screen.dart`) | Audio reciter catalogue, download manager, and licensing gate | List cards with linear progress indicators | Search field uses ad-hoc `TextField`; download buttons use raw `ElevatedButton` | Idle, Downloading, Gated | **P1** |
| **PrayerHomeScreen** | `/prayer` (`lib/features/prayer/presentation/screens/prayer_home_screen.dart`) | Prayer timetable, next prayer card, Qibla compass tab, location picker | Tab bar (`Timetable`, `Qibla`) | Ad-hoc card decorations; city search uses raw `TextField` without shared component | GPS Detect, Manual, Error | **P1** |
| **MonthlyPrayerTimetableScreen** | `/prayer-timetable` (`lib/features/prayer/presentation/screens/monthly_prayer_timetable_screen.dart`) | Monthly prayer schedule table with clipboard export | Scrollable table with month navigation | Unconfigured location state renders plain `Center(child: Text(...))` instead of `AppStateWidget.empty` | Loaded, Unconfigured | **P1** |
| **QadaTrackerScreen** | `/qada` (`lib/features/prayer/presentation/screens/qada_tracker_screen.dart`) | Missed prayer counter with decrement buttons | Vertical card list of 5 daily prayers | Uses raw `AlertDialog` and `ElevatedButton` instead of `AppDialog` and `AppButton` | Zero, Positive Count, Dialog | **P1** |
| **MosqueProfileScreen** | `/mosque` (`lib/features/prayer/presentation/screens/mosque_profile_screen.dart`) | Local mosque Iqama offsets and departure alerts | Profile list with FAB | Empty state renders raw `Center(child: Column(...))` instead of `AppStateWidget.empty`; uses raw `FloatingActionButton` | Empty, Loaded, Sheet Modal | **P1** |
| **TravelHubScreen** | `/travel` (`lib/features/prayer/presentation/screens/travel_hub_screen.dart`) | Traveler rulings (Qasr/Jam') and Hisn al-Muslim travel supplications | Multi-card scroll view with compass | Inconsistent card borders and spacing | Normal, Qibla Active | **P2** |
| **AdhkarHomeScreen** | `/adhkar` (`lib/features/adhkar/presentation/screens/adhkar_home_screen.dart`) | Morning, Evening, Post-Prayer, and HadeethEnc supplications with persistent counters | Category chip row + dhikr cards | Custom `_buildCategoryChip` instead of `AppChip`; custom `_buildSectionHeader` instead of `AppSectionHeader` | Category Filter, Counters | **P1** |
| **QiblaHomeScreen** | `/qibla` (`lib/features/qibla/presentation/screens/qibla_home_screen.dart`) | Standalone Qibla compass with geomagnetic declination | Circular compass dial with calibration hints | Compass ring and cardinal points use hardcoded colors | Calibrated, Needs Calibration | **P2** |
| **HadithHomeScreen** | `/hadith` (`lib/features/hadith/presentation/screens/hadith_home_screen.dart`) | Complete 42 Hadith of Imam An-Nawawi with HadeethEnc commentary | Search field + scope chips + Hadith cards | Uses Flutter raw `ChoiceChip` instead of `AppChip`; uses raw `TextField`; empty state is raw `Text` | 1-20 / 1-42 Scope, Empty | **P1** |
| **TasbeehHomeScreen** | `/tasbeeh` (`lib/features/tasbeeh/presentation/screens/tasbeeh_home_screen.dart`) | Digital Masbaha counter with tactile tap area and haptics | Preset chips + central circular counter | Uses raw `ChoiceChip`; reset confirmation uses raw `AlertDialog` instead of `AppDialog` | In Progress, Target Met | **P1** |
| **CalendarHomeScreen** | `/calendar` (`lib/features/calendar/presentation/screens/calendar_home_screen.dart`) | Hijri monthly calendar with White Days & Friday indicators | 7-day column grid with month switcher | Day cell selection styling uses ad-hoc borders | Month View, Day Detail | **P2** |
| **RamadanHubScreen** | `/ramadan` (`lib/features/calendar/presentation/screens/ramadan_hub_screen.dart`) | Fasting countdown, Suhoor/Iftar times, Taraweeh tracker | Multi-card hub with countdown badge | Time countdown badge uses raw containers | Fasting, Iftar Met, Taraweeh | **P2** |
| **GoodDeedsHomeScreen** | `/good-deeds` (`lib/features/good_deeds/presentation/screens/good_deeds_home_screen.dart`) | Daily personal habits check-off and tracker | Progress bar + category chips + habits list | Uses raw `FilterChip`; add habit uses raw `AlertDialog`; empty state is raw `Center` | Incomplete, Completed, Empty | **P1** |
| **SharingHomeScreen** | `/sharing` (`lib/features/sharing/presentation/screens/sharing_home_screen.dart`) | Museum-grade share card generator (1:1 & 9:16) for Ayahs & Hadiths | Card preview + theme/aspect ratio chips + action row | Extensive custom canvas/reparenting logic; chip controls use custom buttons | Ayah / Hadith, Themes | **P2** |
| **SettingsHomeScreen** | `/settings` (`lib/features/settings/presentation/screens/settings_home_screen.dart`) | Appearance, language, calculation method, audio storage, licensing | Grouped list items under section headers | Uses private `_buildSectionHeader` instead of `AppSectionHeader`; calculation dialogs use raw `AlertDialog` | Light/Dark/System, En/Ar | **P1** |
| **ContentProvenanceScreen** | `/provenance` (`lib/features/settings/presentation/screens/content_provenance_screen.dart`) | Detailed legal and copyright attribution ledger | List of cards with category badges and license summaries | Badges use custom containers with manual opacity values | Normal | **P2** |
| **NamesOfAllahScreen** | `/names-of-allah` (`lib/features/reference/presentation/screens/names_of_allah_screen.dart`) | 99 Names of Allah with meanings and Quranic citations | Search field + 2-column grid cards | Uses plain `AppBar` instead of `NoorAppBar`; empty state uses raw `Text`; search field has custom decoration | Grid View, Modal Detail, Empty | **P1** |
| **PrayerGuideScreen** | `/prayer-guide` (`lib/features/reference/presentation/screens/prayer_guide_screen.dart`) | Illustrated guide for Wudu & Salah step-by-step | TabBar (`Wudu`, `Salah`) + step cards | Uses plain `AppBar` instead of `NoorAppBar`; cards use manual border styling | Step View, Arabic/English | **P2** |
| **HajjUmrahGuideScreen** | `/hajj-umrah` (`lib/features/reference/presentation/screens/hajj_umrah_guide_screen.dart`) | Interactive pilgrimage rituals with step completion checkboxes | TabBar (`Umrah`, `Hajj`) + ritual steps | Inconsistent checkbox and card padding | Step View, Checked Steps | **P2** |
| **AlphabetGuideScreen** | `/alphabet` (`lib/features/reference/presentation/screens/alphabet_guide_screen.dart`) | Arabic alphabet articulation and Tajweed rules guide | TabBar (`Alphabet`, `Tajweed`) + letter cards | Uses custom private `_buildSectionHeader`; letter shape grid uses ad-hoc containers | Letter View, Rule Cards | **P1** |
| **AppErrorScreen** | App Router (`lib/core/routing/app_error_screen.dart`) | Fallback route for invalid navigation | Error icon with restart button | Basic; needs alignment with `AppStateWidget.error` | Error | **P2** |
| **RecoveryRequiredScreen** | App Entry (`lib/app/recovery_required_screen.dart`) | Database integrity failure recovery screen | Error banner with reset option | Functional, needs design token styling | Critical Error | **P3** |

---

## 4. Key Usability & Consistency Issues Categorized

### 4.1 Inconsistent Color & Alpha Usage
- Across several screens (`home_screen.dart`, `adhkar_home_screen.dart`, `good_deeds_home_screen.dart`, `names_of_allah_screen.dart`), developers used `withValues(alpha: 0.12)`, `withValues(alpha: 0.15)`, `withValues(alpha: 0.25)`, or `withAlpha(20)`.
- Solution: Centralize semantic surface and container tokens in `AppColors`:
  - `AppColors.accent(context)`
  - `AppColors.accentSubtle(context)`
  - `AppColors.accentBorder(context)`
  - `AppColors.cardBorder(context)`
  - `AppColors.surfaceSubtle(context)`
  - `AppColors.textPrimary(context)`
  - `AppColors.textSecondary(context)`

### 4.2 Fragmented Chip Implementations
- `AppChip` exists in `lib/core/widgets/app_chip.dart` with accessible 48px touch targets.
- However, `HadithHomeScreen` and `TasbeehHomeScreen` use Flutter's raw `ChoiceChip`.
- `GoodDeedsHomeScreen` uses `FilterChip`.
- `AdhkarHomeScreen` implements its own `_buildCategoryChip` container.
- Solution: Enhance `AppChip` with support for single-selection, filter toggling, leading icons, badge counts, and integrate it across all four screens.

### 4.3 Section Header Duplication
- `lib/core/widgets/section_header.dart` was an older duplicate of `app_section_header.dart` and was unused.
- `SettingsHomeScreen`, `AdhkarHomeScreen`, and `AlphabetGuideScreen` each wrote private `_buildSectionHeader` methods with mismatched font weights, paddings, and leading icon spacing.
- Solution: Remove obsolete `section_header.dart` and migrate all screen headers to `AppSectionHeader`.

### 4.4 Ad-Hoc Search Input Fields
- `QuranHomeScreen`, `HadithHomeScreen`, `NamesOfAllahScreen`, and `RecitersDownloadsScreen` each created independent `TextField` widgets with varying borders, clear icons, and paddings.
- Solution: Introduce `AppSearchField` widget adhering to the 48px minimum touch target, calm background fill, consistent search and clear icons, and responsive RTL support.

### 4.5 Inconsistent Dialogs and Bottom Sheets
- `AppDialog` exists in `lib/core/widgets/app_dialog.dart`.
- Yet `TasbeehHomeScreen`, `QadaTrackerScreen`, `GoodDeedsHomeScreen`, and `SettingsHomeScreen` each used raw `AlertDialog` with unstyled default buttons.
- Solution: Migrate all modal confirmations and input prompts to `AppDialog`.

### 4.6 Empty, Error, and Loading States
- `AppStateWidget` is the approved pattern (`.loading()`, `.empty()`, `.error()`).
- However, empty search queries or empty lists in `HadithHomeScreen`, `NamesOfAllahScreen`, `GoodDeedsHomeScreen`, `MosqueProfileScreen`, and `MonthlyPrayerTimetableScreen` simply rendered plain `Center(child: Text(...))`.
- Solution: Replace all ad-hoc fallback text with `AppStateWidget.empty(...)` or `AppStateWidget.error(...)`.

---

## 5. Prioritization Matrix

- **P0 (Critical / Data Integrity / Breaking)**: None. Core data, Tanzil Quran text, and 391 tests are completely healthy.
- **P1 (High / Core Journey Consistency)**:
  - Centralize theme tokens and theme extensions (`AppColors`, `AppTypography`, `AppTheme`).
  - Introduce `AppSearchField`.
  - Migrate all duplicated chip styles to `AppChip`.
  - Migrate duplicated section headers to `AppSectionHeader`.
  - Replace raw `AlertDialog` calls with `AppDialog`.
  - Replace ad-hoc empty states with `AppStateWidget`.
  - Unify `HomeScreen`, `QuranHomeScreen`, `HadithHomeScreen`, `AdhkarHomeScreen`, `SettingsHomeScreen`, `TasbeehHomeScreen`.
- **P2 (Medium / Secondary Screen Polish)**:
  - Unify reference screens (`NamesOfAllahScreen`, `PrayerGuideScreen`, `HajjUmrahGuideScreen`, `AlphabetGuideScreen`).
  - Unify prayer sub-screens (`MonthlyPrayerTimetableScreen`, `QadaTrackerScreen`, `MosqueProfileScreen`, `TravelHubScreen`).
  - Standardize `RecitersDownloadsScreen` and `RamadanHubScreen`.
- **P3 (Low / Polish)**:
  - Error screen and edge-case recovery screens.
