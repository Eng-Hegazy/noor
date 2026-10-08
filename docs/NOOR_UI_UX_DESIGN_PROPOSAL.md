# NOOR (نور) — Master UI/UX Design Proposal & System Specification (Revision 4)

**Author**: Senior Product Designer, Mobile UI/UX Architect, and Design Systems Lead  
**Product**: NOOR (نور) — Free, Global, Offline-First Islamic Application  
**Status**: Final Pre-Implementation Correction Pass Complete — **Awaiting Product Review & Approval**  
**Engineering Directive**: **Documentation & Audit Only — Production Application Code Remains 100% Untouched**  
**Target Environment**: Flutter (iOS & Android)  
**Date**: October 2026  

---

## 1. Executive Summary & Product Vision

**NOOR (نور)** is conceived as a timeless digital sanctuary: an ad-free, tracking-free, completely offline-capable mobile application built as a perpetual Sadaqah Jariyah.

Unlike contemporary commercial Islamic utilities that treat the user as an advertising target or an engagement metric to be maximized through gamified dopamine loops, NOOR exists solely to facilitate sincere worship (*'Ibadah*), contemplation (*Tadabbur*), and daily remembrance (*Dhikr*).

This document establishes the corrected, implementation-ready visual, typographic, architectural, and ergonomic specification for NOOR V1. It records verified license compatibility terms, technical feasibility distinctions, explicit content integrity requirements, and a quiet, contemplative home architecture.

### Core Technical & Architectural Alignment
The proposed UI/UX is engineered strictly around NOOR's verified foundation:
- **Zero Backend Dependency**: Every feature (Quran reader, prayer calculations, Qibla compass, Adhkar counters, and search) operates entirely locally on device.
- **Instantaneous Pre-Populated Database**: The UI connects directly to the audited `noor.sqlite` database (containing 114 Surahs, 6,236 Ayahs, and Tanzil CC BY 3.0 provenance) via Drift and Riverpod, guaranteeing sub-5ms query latencies.
- **Zero AI in V1, V2, or V3**: No generative assistants, chatbots, or algorithmic fatwas exist in any user journey.
- **Total Respect for Sacred Text**: The Quranic Uthmani text remains visually paramount, never subordinate to UI decoration or chrome.
- **Zero Production Code Touched**: This phase is strictly documented; zero production files (`lib/`, `pubspec.yaml`, assets) have been altered.

---

## 2. Quran Typography Licensing & Asset Verification

### 2.1 The KFGQPC Position: NOT CLEARED for V1
KFGQPC resources demonstrate that specialized Uthmanic font/data packages and line-level metadata exist. However:
> **The existence of these resources does not by itself establish that NOOR has redistribution rights for the exact assets required by the application.**

- **Copyright Owner**: King Fahd Glorious Qur'an Printing Complex (KFGQPC), Ministry of Islamic Affairs, Kingdom of Saudi Arabia.
- **Current Status for V1**: **❌ NOT CLEARED**. NOOR has not established that the exact required KFGQPC assets are cleared for redistribution inside the NOOR application binary.
- **Future Reconsideration Criteria**: May be reconsidered in a future phase only after:
  1. Exact external font and data assets are identified.
  2. Exact licensing and usage terms are verified.
  3. Redistribution permissions (including mobile application binary bundling) are established.
  4. Technical integration and line shaping are validated.

### 2.2 Approved Quran Typeface: Amiri Quran (SIL Open Font License 1.1)

#### Licensing & Suitability Evaluation
> **Amiri Quran is suitable for bundling in NOOR under the SIL Open Font License 1.1, provided the exact distributed font file remains covered by that license and NOOR complies with all applicable license and notice requirements.**
>
> *(Note: This evaluation reflects license compatibility and technical suitability analysis. It does not constitute formal legal advice.)*

- **Type Designer**: Dr. Khaled Hosny (acclaimed Arabic OpenType font engineer).
- **Design Heritage**: Digitized and engineered based on the landmark 1924 Cairo Amiri Press edition (*Mushaf al-Amiri*).
- **License**: **SIL Open Font License (OFL), Version 1.1**.
- **License Compatibility Analysis**:
  - **Bundling with Software**: OFL 1.1 Section 2 permits bundling, embedding, and redistributing the font software within software applications (such as mobile packages).
  - **Standalone Sale Prohibition**: OFL 1.1 Section 1 stipulates that the font software cannot be sold by itself as a standalone product. NOOR is a free, non-commercial application.
  - **Notice & Attribution Requirements**: OFL 1.1 requires that the copyright notice and license text be preserved and made accessible to users in the software distribution.
- **Reserved Font Name (RFN) Clarification**:
  > **The currently verified Amiri licensing information does not establish "Amiri" as a Reserved Font Name. The exact font file/version selected for NOOR must still be verified before distribution.**
  The implementation team must record the exact font filename, commit hash/release tag, and embedded metadata when bundling the asset.
- **Typographic Suitability**:
  - Comprehensive support for Tanzil Uthmani orthography: vowel marks (*Tashkeel*), pause signs (*Al-Waqf*), Sajdah markers, and Ayah end rosettes (*Al-Fawasil*).
  - OpenType vertical stacking metrics that prevent diacritic clipping across mobile rendering engines.
- **Decision**: **✅ APPROVED AS NOOR'S CANDIDATE QURAN TYPEFACE (Subject to exact-file license verification)**.
- **Secondary Backup**: **Scheherazade New** (SIL OFL 1.1 by SIL International).

---

## 3. Quran Reading Architecture & Mushaf Page View Feasibility

### 3.1 Exhaustive Audit of Exact Mushaf Page View Feasibility

#### A. What NOOR Currently Owns / Has
1. **Tanzil Uthmani Arabic Text**: All 6,236 Ayahs stored in `QuranAyahs.textUthmani`.
2. **Surah & Ayah Metadata**: Numbers 1..114, names, and ayah counts.
3. **Canonical Page Numbers**: The `pageNumber` column (1..604) in `QuranAyahs` maps each Ayah to its physical Madinah Mushaf page.
4. **Juz / Hizb / Rub Metadata**: Canonical boundary metadata stored in SQLite.

#### B. Technical & Data Distinctions
- The current NOOR/Tanzil dataset does not appear to provide all line-level layout information required for exact Madinah Mushaf reproduction.
- KFGQPC provides separate Uthmanic font/data resources that demonstrate that page/line-level metadata exists.
- NOOR has **not yet established** that the exact required KFGQPC assets are cleared for redistribution inside the NOOR application.

#### C. Exact Technical & Legal Conclusion
> **Exact Madinah Mushaf reproduction is NOT CLEARED for NOOR V1 because the currently verified NOOR dataset does not provide the required exact line-level layout data, and the required external font/layout assets and redistribution permissions have not yet been established.**
>
> *(Note: This does not mean exact Mushaf rendering is universally impossible; it means it is not approved for NOOR V1 under the currently verified technical assets and rights.)*

#### D. Status of Mushaf-Inspired Page View
A continuous text presentation paginated by `pageNumber` (1..604) without exact line parity:
- **Status**: **⚠️ BLOCKED / REQUIRES CONTENT & LAYOUT VALIDATION** (Excluded from V1 implementation; preserved for future validation across varied mobile viewports).

### 3.2 Definitive V1 Quran Reading Architecture
1. **Exact 15-Line Madinah Mushaf Reproduction**: **❌ NOT CLEARED / EXCLUDED FROM V1**.
2. **Mushaf-Inspired Page View**: **⚠️ BLOCKED / REQUIRES VALIDATION** (Excluded from V1 implementation).
3. **The Sole Approved V1 Reading Experience**: **Accessible Verse-Flow Mode (**✅ APPROVED**)**.
   - Continuous vertical flow with single-column thumb scrolling.
   - Flawless Dynamic Type scaling (approximately 200% scaling where technically applicable) with natural text reflow and zero horizontal clipping.
   - Clean, dignified inline translation directly beneath each verse.
   - Generous touch targets (minimum 48×48dp) for verse actions (bookmarking, audio playback, share card).
4. **Spatial Orientation Bridge in Verse-Flow**:
   To preserve the reader's spatial awareness of the physical Mushaf without breaking reflow, NOOR inserts an understated horizontal divider at every page boundary:
   ```
   ─────── صَفْحَة ٢٩٣ • جُزْء ١٥ ───────
   ```

---

## 4. Content Integrity & Explicit Tanzil Attribution Requirements

The verified Tanzil Quran text is licensed under Creative Commons Attribution 3.0 (CC BY 3.0). The NOOR architecture establishes explicit engineering requirements to preserve these terms:

### 4.1 Engineering Requirements for Tanzil Attribution
1. **Dedicated Licensing Section**:
   > **NOOR must include a dedicated Content & Licensing section that contains the required Tanzil attribution, copyright/license information, and Tanzil link (`tanzil.net`).**
2. **Text Integrity Preservation**:
   > **Quran text integrity must be preserved; application UI formatting must not modify the underlying licensed text content.**
3. **Share Card Attribution**: Every exported Quran verse share card must retain a clear citation referencing the Surah, Ayah, and Tanzil source attribution.

---

## 5. Navigation Architecture: The 4-Tab Core & Settings Accessibility

NOOR rejects the commercial "Tools" or "More" junk drawer. Navigation is built on exactly 4 primary destinations:

```
┌────────────────────────────────────────────────────────────────────────┐
│                        NOOR 4-TAB NAVIGATION                           │
│                                                                        │
│   [ ⌂ Home ]     [ 📖 Qur'an ]     [ ⏱ Prayer & Qibla ]  [ 📿 Remembrance ] │
└────────────────────────────────────────────────────────────────────────┘
```

### 5.1 Settings Accessibility UX Requirement
- Primary access: Settings icon (`⚙`) located in the Top App Bar of the Home screen.
- **Reachability Clarification**:
  > **Settings must remain reasonably reachable from every major application context without requiring the user to navigate all the way back to Home first.**
  *Implementation Guidance*: Settings can be accessed via a consistent Top App Bar action available across top-level screens, or via a shared app bar action, while keeping the primary bottom navigation strictly locked to the 4 spiritual destinations. No 5th tab is added.

### 5.2 Comprehensive Feature Placement Ledger

| Feature / Domain | Primary Location | Access Mechanism |
| :--- | :--- | :--- |
| **Settings** | Top App Bar (Home & Main Contexts) | Accessible gear icon (`⚙`) covering language, prayer calculation methods, audio storage management, and content licensing provenance. |
| **Search** | Qur'an Tab Top App Bar | Search icon (`🔍`) leading to an offline SQLite full-text search across Surahs and Ayahs. |
| **Bookmarks** | Qur'an Tab | Segmented sub-view inside Qur'an tab: `[ السور | الأجزاء | الإشارات المرجعية ]`. |
| **History / Last Read** | Home & Qur'an Tabs | (1) Prominent "Continue Reading" Hero Card on Home; (2) Pinned top banner in Qur'an tab. |
| **Audio Downloads** | Settings & Reader | Managed globally under *Settings > Storage & Audio Downloads*; contextual download prompts appear in the Quran audio player. |
| **Hadith** | Remembrance Tab | Dedicated section: *Forty Hadith An-Nawawi* (verified classical text). |
| **Adhkar** | Remembrance Tab | Dedicated sections: *Morning & Evening Adhkar* and *Post-Prayer Adhkar*. |
| **Tasbeeh** | Remembrance Tab | *Digital Masbaha* with full-screen tap target and custom haptic pulses. |
| **Calendar** | Remembrance Tab & Home | Hijri date displayed in Home header; full monthly lunar calendar in Remembrance tab. |
| **Good Deeds / Sunnah** | Home Screen & Remembrance | Single daily reflection on Home; complete catalog and reflection history in Remembrance tab. |
| **Share Cards** | Contextual Action Sheet | Bottom sheet invoked directly from any Ayah, Hadith, or Dhikr card. |

*Result: Exactly 4 primary tabs. No 5th tab; zero unorganized "Tools" dumping.*

---

## 6. Home Screen Architecture: Calmer Sanctuary (Approach B)

Home is an unhurried, contemplative sanctuary consisting of **three serene cards** beneath a spiritual greeting:

```
+-------------------------------------------------------------+
|  NOOR نور                               26 Rabi' I 1448 ⚙   |
|  السلام عليكم ورحمة الله • Peace be upon you                |
+-------------------------------------------------------------+
|  [ 1. PRAYER TIMELINE HERO CARD (Minimal) ]                 |
|   NEXT PRAYER                      COUNTDOWN                |
|   Maghrib • المغرب                  00:28:14                 |
|   Today at 17:42                   Time until prayer        |
|                                                             |
|   Fajr      Dhuhr      Asr       [MAGHRIB]     Isha         |
|    ●          ●          ●           ◎           ○          |
|   (Tapping card navigates to Prayer & Qibla Tab)            |
+-------------------------------------------------------------+
|  [ 2. CONTINUE READING HERO CARD ]                          |
|   📖 LAST READ POSITION                                     |
|   Surah Al-Kahf (الكهف) • Ayah 28                           |
|   Page 297 • Juz 15                                         |
|   "وَٱصْبِرْ نَفْسَكَ مَعَ ٱلَّذِينَ يَدْعُونَ رَبَّهُم..."         |
|   [ Continue Reading -> ]  (1 tap resumes exact scroll)     |
+-------------------------------------------------------------+
|  [ 3. DAILY SUNNAH REFLECTION ]                             |
|   "Smiling in the face of your brother is an act of charity"|
|   — Jami` at-Tirmidhi (Verified)                            |
|   [ ✓ Reflect / Done Today ]                                |
+-------------------------------------------------------------+
| [⌂ Home]       [📖 Quran]       [⏱ Prayer]       [📿 Dhikr] |
+-------------------------------------------------------------+
```

### Hierarchy & Content Rules
1. **Spiritual Greeting & Time Context**: Subtle NOOR emblem, Hijri date, Gregorian date, and personalized peaceful greeting ("السلام عليكم ورحمة الله").
2. **Minimal Prayer Hero**: Upcoming prayer name, exact time, countdown, and an understated linear 5-dot day track. Tapping anywhere on the card navigates directly to Tab 3 (*Prayer & Qibla*).
3. **Continue Reading Hero**: Exact Surah, Ayah, Page, and Juz. Single tap resumes the reader at that exact scroll position.
4. **Daily Sunnah Reflection**: A single verified Hadith or suggested Sunnah action for daily reflection.
5. **Strict Exclusions**:
   - ❌ NO shortcut icon grids.
   - ❌ NO streak flames or gamified badges.
   - ❌ NO promotional banners or donation appeals.
   - ❌ NO utility buttons (Qibla, notifications) cluttering the hero.

---

## 7. Location & Prayer Calculation Architecture

### 7.1 Location Architecture Distinctions
The V1 architecture clearly distinguishes the following stages of location handling:
1. **Automatic Location Acquisition**: Local hardware GPS acquisition via `geolocator`. Zero coordinates are transmitted over the network.
2. **Permission Denied**: System prompt declined by user.
3. **GPS / Location Unavailable**: Device sensor hardware missing or disabled.
4. **Manual Location Selection**: Direct user selection of country/city or coordinate entry.
5. **Timezone Determination**: Read directly from native device clock (`DateTime.now().timeZoneOffset`), ensuring carrier-managed DST synchronization.
6. **Prayer Calculation Location**: Coordinates passed to `adhan_dart` locally in memory.

### 7.2 Re-Evaluation of Capital Fallback: OPEN / REQUIRES FINAL PRODUCT DECISION
> **If automatic location is unavailable or denied, NOOR should provide a clear manual location-selection path rather than silently substituting an arbitrary capital city.**

- **Rationale**: Silent fallback to a capital city can produce materially inaccurate prayer times for users residing outside that metropolitan area (often differing by 15–30+ minutes across large countries).
- **Decision Status**: **⚠️ OPEN / REQUIRES FINAL PRODUCT DECISION**.
  - A 2,000-city offline database remains **❌ REJECTED** (APK bloat, DST sync maintenance).
  - Silent automatic substitution of capital cities is **prohibited**.
  - Manual location selection UI is the primary fallback path when GPS is unavailable.

---

## 8. Adhan Audio Licensing & Notification Behavior

### 8.1 Licensing Policy
> **NO third-party Adhan recording will be bundled with NOOR unless its exact redistribution license and permissions are explicitly verified.**

If an Adhan recording is evaluated in the future, documentation and verification must confirm:
1. Recording copyright ownership.
2. Exact license grant.
3. Redistribution permission.
4. Commercial-use compatibility where applicable.
5. Mobile application binary (APK/IPA) bundling permission.

### 8.2 V1 Default Notification Behavior
- **Default Behavior**: Standard **native OS notification sound/chime**, accompanied by rich localized text alerts (e.g., *"Time for Maghrib prayer (17:42) in Cairo"*).
- **Persistent Floating Audio Mini-Player**: The persistent 64dp docked mini-player UI direction remains approved for Quran recitation audio content that is verified and cleared for use.

---

## 9. Brand Identity & Realistic Visual Signatures

NOOR's visual signature is defined by **spiritual restraint**, not ornamental clutter:

```
┌────────────────────────────────────────────────────────────────────────┐
│                        NOOR BRAND PALETTE                              │
│                                                                        │
│   Deep Pine Teal      Antique Gold       Warm Ivory      Obsidian Dark │
│     [#0E4749]          [#C9A24B]          [#FAF8F4]        [#0F1615]   │
│   Primary Ground       Noble Light       Cotton Paper     OLED Night   │
└────────────────────────────────────────────────────────────────────────┘
```

### Evaluation of Signatures (6-Criteria Audit)
1. **Parchment & Pine Palette**: Retained. Reduces glare via Warm Ivory (`#FAF8F4`), OLED savings via Obsidian (`#0F1615`), and calm grounding via Deep Pine Teal (`#0E4749`).
2. **Static Nūr Ayah Rosette (الفاصلة النورانية)**: Clean, single-color static hairline vector rosette encasing the Arabic ayah numeral. Stripped of all glowing/animated bloom effects.
3. **Persistent Floating Audio Mini-Player**: Restrained 64dp mini-player docked above navigation tabs during recitation playback.
4. **Linear 5-Prayer Timeline**: Serene horizontal track with 5 prayer indicator dots. Replaced circular arc concept to eliminate clutter.
5. **Archival Typographic Share Card**: Museum-grade typographic canvas with generous margins and strict Tanzil CC BY 3.0 attribution. Stripped of heavy ornamental floral borders.
6. **Watermarks BANNED from App Content**: 8-point geometric star watermarks are **strictly prohibited** from reading, prayer, and dashboard screens. Confined exclusively to App Icon geometry and the launch splash emblem.

---

## 10. App Icon & Splash Screen Specification

- **App Icon**:
  - Deep Pine Teal squircle (`#0E4749`) with smooth continuous curvature.
  - Centered Antique Gold (`#C9A24B`) calligraphic **نور** emblem.
  - Micro-texture hairline 8-point star watermark embedded in the background at 8% opacity.
  - Adheres strictly to Android Adaptive Icon layers and iOS App Store HIG.
- **Splash Screen**:
  - Instantaneous native boot without artificial branding delays or flickering spinners.
  - Seamless transition from platform splash into the Flutter runtime.

---

## 11. Expanded Share Card System

Provides museum-grade shareable canvases formatted for WhatsApp, Telegram, and Instagram:
- **Aspect Ratios**: **1:1 (Square)** and **9:16 (Story)**.
- **Card Types**:
  1. *Quran Verse Cards*: Amiri Quran Arabic text, verified translation, Surah name, Ayah number, and Tanzil CC BY 3.0 attribution.
  2. *Hadith Cards*: Arabic text, English translation, and authentic collection reference (e.g., *Sahih al-Bukhari 13*).
  3. *Daily Sunnah Deed Cards*: Contemplative quote with practical Sunnah reminder.
- **Visual Themes**: Warm Ivory Paper, Obsidian Emerald Night, and Minimal Borderless.

---

## 12. Accessibility & Inclusivity Engineering

### 12.1 Accurate Accessibility Claim
> **Standard**: NOOR is **designed toward WCAG 2.1 AAA contrast targets where applicable**.  
> We do NOT claim unconditional WCAG AAA compliance, as certain complex Quranic orthographic scripts and dynamic rendering constraints require nuanced engineering.

### 12.2 Accessibility Domain Breakdown
1. **Contrast Targets**:
   - Primary reading text: Charcoal `#1B2423` on Warm Ivory `#FAF8F4` achieves **14.2:1** (exceeds AAA requirement of 7.0:1).
   - Night mode: Chalk `#EDEDED` on Obsidian `#0F1615` achieves **15.1:1** (exceeds AAA requirement).
   - Secondary metadata labels target WCAG AA (minimum 4.5:1).
2. **Dynamic Text Scaling**:
   - Verse-Flow mode supports scaling up to approximately **200%** with natural vertical reflow where technically applicable.
   - *Technical Limitation*: Classical Arabic Quran typography involves stacked diacritics (*Tashkeel*). Line-heights are engineered with generous minimums (`1.8`–`2.2`) to prevent diacritic clipping at high scales.
3. **Screen Reader Semantics (VoiceOver & TalkBack)**:
   - Ayah components are wrapped in a single semantic node to read Surah name, Ayah number, Arabic text, and translation in one cohesive sentence.
   - Live prayer countdown timer updates are throttled so accessibility labels update only once per minute to avoid flooding screen reader output.
4. **Touch Targets**:
   - Every interactive control (navigation tabs, audio buttons, verse tap targets) enforces a physical touch target of at least **48×48dp** (conforming to WCAG 2.5.5 / 2.5.8).
5. **RTL / Bidirectional Layout**:
   - Full native RTL mirroring using directional widgets (`EdgeInsetsDirectional`, `AlignmentDirectional`), preserving natural reading flow for Arabic and LTR for English.
6. **Reduced Motion**:
   - System animations respect `MediaQuery.disableAnimations` and `prefers-reduced-motion`, falling back to instant opacity cuts.
7. **Quran Typography Screen-Reader Limitations**:
   - Because classical Quranic orthography includes non-standard Unicode marks (such as small high Meem, empty center low stop, etc.), some operating system text-to-speech engines may mispronounce or skip certain diacritics.

---

## 13. Baseline Testing & Verification Scope

The current analyzer and test results:
- `flutter analyze --no-pub` → 0 issues.
- `flutter test --no-pub` → 48/48 tests passing.

> **The existing analyzer/test results establish a healthy pre-implementation baseline. Once UI implementation begins, new widget, interaction, accessibility, and regression tests must be added for the newly implemented surfaces.**

---

## 14. Final Product Decision Matrix

| Decision Area | Status | Final Decision & Specification |
| :--- | :--- | :--- |
| **Quran Typeface** | **✅ APPROVED** | **Approved Quran Typeface: Amiri Quran (SIL OFL 1.1)**. Suitable for bundling under OFL 1.1 Section 2; exact font file/version to be recorded upon integration; attribution included in app. |
| **KFGQPC Font** | **❌ NOT CLEARED** | **Prohibited for V1**. Current evidence does not establish redistribution rights for the required application assets. |
| **Verse-Flow Default** | **✅ APPROVED** | **Accessible Verse-Flow Mode is the sole active reading mode for V1**. Dynamic Type scaling (~200%), single-column thumb scrolling. |
| **Exact 604-Page Mushaf** | **❌ NOT CLEARED** | **Prohibited for V1**. Currently verified dataset lacks line-level layout data, and required font/layout redistribution rights are not established. |
| **Mushaf Page View** | **⚠️ OPEN / REQUIRES VALIDATION** | **Blocked from V1 Implementation**. Requires layout validation across varied mobile viewports before it can be responsibly built. |
| **Navigation Shell** | **✅ APPROVED** | **4-Tab Core: `[ Home | Qur'an | Prayer & Qibla | Remembrance ]`**. Eliminates generic "Tools" junk drawer. |
| **Settings Reachability** | **✅ APPROVED** | **Settings reachable from Home and major contexts** via Top App Bar without navigating back to Home first. No 5th tab added. |
| **Home Architecture** | **✅ APPROVED** | **Approach B (Calmer Home)**: Exactly 3 serene cards (Minimal Prayer Timeline, Continue Reading, Daily Sunnah). Qibla and notifications moved to Prayer tab. |
| **Location Architecture**| **⚠️ OPEN / REQUIRES VALIDATION** | **On-Device Sensor GPS + Manual Selection**. Silent capital fallback is prohibited to prevent prayer inaccuracies; manual selection path required when GPS is denied. |
| **Adhan Audio** | **✅ APPROVED (V1 Default)** | **Native OS notification chimes and text alerts**. Third-party Adhan recordings prohibited unless exact redistribution license is verified. |
| **Accessibility Claim** | **✅ APPROVED** | **"Designed toward WCAG 2.1 AAA contrast targets where applicable"**. Accurate, precise engineering standard without overstatement. |
| **Brand Identity** | **✅ APPROVED** | **Parchment & Pine Palette with static vector signatures**. Watermarks completely banned from app reading screens. |
| **Share Cards** | **✅ APPROVED** | **Contextual Action Sheet**. 1:1 and 9:16 museum-grade typographic cards with Tanzil CC BY 3.0 attribution. |

---

## 15. Implementation Gate: Classification of Major UI Areas

```
┌────────────────────────────────────────────────────────────────────────┐
│                        IMPLEMENTATION GATE                             │
│                                                                        │
│   [ 🟢 GREEN: Ready ]     [ 🟡 YELLOW: Validation ]     [ 🔴 RED: Blocked ] │
└────────────────────────────────────────────────────────────────────────┘
```

### 🟢 GREEN — Approved for V1 (Ready for Implementation)
- **Quran Reader — Verse Flow**: Single-column vertical flow with page boundary dividers.
- **Home Structure**: Approach B (Greeting, Minimal Prayer Timeline, Continue Reading hero, Daily Sunnah).
- **4-Tab Navigation**: `[ Home | Qur'an | Prayer & Qibla | Remembrance ]`.
- **Prayer Timeline**: Linear 5-point day track.
- **Prayer & Qibla Screen**: Daily timetable, astronomical calculation engine via `adhan_dart`, and native notification toggles.
- **Remembrance Tab**: Morning/Evening Adhkar, Post-Prayer Adhkar, Digital Masbaha, Forty Hadith An-Nawawi, and Hijri Calendar.
- **Settings Screen**: Language selector, prayer calculation method, audio storage manager, and licensing credits.
- **Accessibility Direction**: RTL, semantic labels, 48×48dp targets, dynamic scaling.
- **Share Cards**: Contextual bottom sheet modal with 1:1 and 9:16 export.
- **Amiri as Candidate Font**: Bundling official, unmodified `AmiriQuran.ttf` under SIL OFL 1.1, subject to exact-file license verification.
- **Tanzil Text Attribution**: Bundling Tanzil Uthmani text with mandatory dedicated licensing section and text integrity guarantees.
- **Native OS Notification Sound/Chime**: Default notification alert behavior for V1.

### 🟡 YELLOW — Requires Clarification / Verification (Blocked from Implementation)
- **Mushaf-Inspired Visual Treatment**: Continuous page view layout fitting across mobile screen sizes.
- **Future Exact Mushaf Support**: Establishing line-level metadata and cleared assets.
- **Third-Party Audio / Commissioned Adhan**: Verifying recording ownership, licenses, and mobile binary distribution rights.
- **Location Fallback Architecture**: Defining manual location selection UX and dataset.
- **Exact Font Asset / Version Verification**: Recording embedded font metadata upon asset import.

### 🔴 RED — Not Allowed in V1 (Must NOT Be Implemented)
- **Exact 15-Line Madinah Mushaf Implementation**: Without cleared assets and line-level layout data.
- **KFGQPC Assets**: Without verified redistribution permission.
- **Third-Party Adhan Recording**: Without explicit redistribution clearance.
- **Unverified Large City Database**: Introduced solely as an arbitrary fallback.
- **Any Unverified Licensed Content**: Any content lacking clear license provenance.

---

## 16. Scope Guard: Preservation of Foundational Principles

Before proceeding, the specification was re-verified against NOOR's immutable principles:
- **Zero AI**: No chatbots, LLMs, or generated religious text in V1, V2, or V3.
- **Zero Accounts**: No authentication, registration, or cloud profiles.
- **Zero Backend**: 100% offline-capable; runs entirely from local SQLite.
- **Zero Ads & Zero Tracking**: No advertising SDKs, analytics tracking, or behavioral telemetry.
- **Religious Content Integrity**: Authentic Tanzil Uthmani text with immutable CC BY 3.0 provenance.

---

## 17. Readiness Confirmation

> **UI implementation has NOT started.**  
> **Production Dart code in `lib/` has NOT been modified.**  
> **No Flutter screens, widgets, or assets have been added.**  
> **All tests continue to pass cleanly (48/48).**  
> **This document represents the finalized, audited specification awaiting your explicit approval.**
