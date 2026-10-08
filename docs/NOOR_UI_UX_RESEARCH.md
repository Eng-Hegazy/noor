# NOOR (نور) — UI/UX Competitor & Technical Research (Revision 4)

**Role**: Senior Product Designer, UX Researcher, Mobile UI/UX Architect  
**Project**: NOOR (نور) — Free, Global, Offline-First Islamic Application  
**Status**: Final Pre-Implementation Correction Pass Complete (No production UI code written)  
**Date**: October 2026  

---

## 1. Executive Research Summary

In this final pre-implementation audit for **NOOR (نور)**, we evaluated the legal, technical, typographic, and ergonomic feasibility of every core subsystem before approving UI implementation.

Specifically, this revision resolves:
1. **Quran Typography Legal Verification**: Detailed analysis of SIL Open Font License 1.1 for Amiri Quran bundling in mobile application binaries (iOS `.ipa` and Android `.apk`), distinguishing license compatibility from legal advice.
2. **Amiri Reserved Font Name (RFN) Clarification**: Removing unconditional assumptions and establishing verification protocols for font file selection.
3. **Mushaf Page View Feasibility & KFGQPC Distinctions**: Investigating data requirements (line-level metadata vs. page metadata) and establishing that exact Madinah Mushaf reproduction is **not cleared** under current NOOR assets and rights.
4. **Content Integrity & Tanzil CC BY 3.0 Attribution**: Defining engineering requirements to protect Quran text integrity and surface mandatory licensing notices.
5. **Home Screen Density & Ergonomic Audit**: Comparative evaluation of a high-density utility dashboard (Approach A) versus a calm, contemplative spiritual sanctuary (Approach B).
6. **Adhan Audio Licensing Policy**: Establishing that no third-party Adhan recordings will be bundled unless exact redistribution rights are verified.
7. **Location & Prayer Engine Architecture**: Re-evaluating fallback mechanisms and establishing that silent capital substitution is unacceptable due to prayer time inaccuracies.

---

## 2. Quran Typography Licensing Investigation

### 2.1 The KFGQPC Position: NOT CLEARED for V1
KFGQPC resources demonstrate that specialized Uthmanic font/data packages and line-level metadata exist. However:
> **The existence of these resources does not by itself establish that NOOR has redistribution rights for the exact assets required by the application.**

- **Copyright Holder**: King Fahd Glorious Qur'an Printing Complex (KFGQPC), Ministry of Islamic Affairs, Kingdom of Saudi Arabia.
- **Current Status for V1**: **❌ NOT CLEARED**. NOOR has not established that the exact required KFGQPC assets are cleared for redistribution inside the NOOR application binary.
- **Future Reconsideration**: Reconsidered only after exact assets are identified, exact licensing terms are verified, redistribution rights are established, and technical integration is validated.

---

### 2.2 Approved Quran Typeface: Amiri Quran (SIL Open Font License 1.1)

#### Overview
Designed by Dr. Khaled Hosny, **Amiri Quran** is an open-source classical Naskh typeface engineered specifically for Quranic typesetting following the landmark 1924 Cairo Amiri Press edition (*Mushaf al-Amiri*).

#### Licensing & Suitability Evaluation
> **Amiri Quran is suitable for bundling in NOOR under the SIL Open Font License 1.1, provided the exact distributed font file remains covered by that license and NOOR complies with all applicable license and notice requirements.**
>
> *(Note: This reflects license compatibility and technical suitability analysis. It does not constitute formal legal advice.)*

- **License**: **SIL Open Font License (OFL), Version 1.1**.
- **Redistribution & Embedding Analysis**:
  - **Section 2 Authorization**: OFL 1.1 Section 2 permits bundling, embedding, and redistributing the font software within software applications (such as iOS and Android binaries) with no royalties.
  - **Section 1 Compliance**: OFL Section 1 prohibits selling the font software by itself. NOOR is a free, non-commercial application.
  - **Notice & Attribution Requirements**: Requires retaining the copyright notice (*"Copyright 2010-2022 The Amiri Project Authors"*) and license text within the app distribution (in the app's About / Legal / Content Licensing screen).
- **Reserved Font Name (RFN) Clarification**:
  > **The currently verified Amiri licensing information does not establish "Amiri" as a Reserved Font Name. The exact font file/version selected for NOOR must still be verified before distribution.**
  The implementation team must record the exact font filename, commit hash/release tag, and embedded metadata when bundling the asset.
- **Typographic Suitability**:
  - Complete support for Tanzil Uthmani orthography: vowel marks (*Tashkeel*), pause signs (*Al-Waqf*), Sajdah markers, and Ayah end markers.
  - OpenType vertical mark stacking metrics prevent glyph clipping across mobile platforms.
- **Verdict**: **✅ APPROVED AS NOOR'S CANDIDATE QURAN TYPEFACE (Subject to exact-file license verification)**.

#### Secondary Alternative: Scheherazade New (SIL International)
- **License**: SIL Open Font License 1.1.
- **Characteristics**: Traditional Naskh script optimized for screen reading across diverse Arabic script traditions. Verified backup candidate.

---

## 3. Mushaf Page View Feasibility & Licensing Audit

### 3.1 What NOOR Currently Owns / Has
- **Tanzil Uthmani Arabic Text**: All 6,236 Ayahs stored in `QuranAyahs.textUthmani`.
- **Surah & Ayah Metadata**: Numbers, names, and ayah counts.
- **Canonical Page Numbers**: The `pageNumber` column (1..604) in `QuranAyahs` maps each Ayah to its physical Madinah Mushaf page.
- **Juz / Hizb / Rub Boundaries**: Fully mapped in SQLite.

### 3.2 Technical & Data Distinctions
- The current NOOR/Tanzil dataset does not appear to provide all line-level layout information required for exact Madinah Mushaf reproduction.
- KFGQPC provides separate Uthmanic font/data resources that demonstrate that page/line-level metadata exists.
- NOOR has **not yet established** that the exact required KFGQPC assets are cleared for redistribution inside the NOOR application.

### 3.3 Exact Technical & Legal Conclusion
> **Exact Madinah Mushaf reproduction is NOT CLEARED for NOOR V1 because the currently verified NOOR dataset does not provide the required exact line-level layout data, and the required external font/layout assets and redistribution permissions have not yet been established.**
>
> *(Note: This does not mean that exact Mushaf rendering is universally impossible; it means it is not approved for NOOR V1 under the currently verified technical assets and rights.)*

### 3.4 Feasibility of "Mushaf-Inspired Page View"
Can NOOR query ayahs by `pageNumber` and display them in a continuous page container using Amiri Quran?
- **Technical Evaluation**: Grouping ayahs by page (1..604) into a continuous block is simple in SQLite (`WHERE page_number = ?`), but displaying that text inside varied mobile screen viewports (e.g., iPhone SE `16:9` vs. iPad `4:3`) causes unpredictable page overflow or underflow without dynamic font-shrinking that would compromise legibility for elderly readers.
- **Verdict**:
  - Exact 15-line Madinah Mushaf reproduction: **❌ NOT CLEARED / EXCLUDED FROM V1**.
  - Mushaf-inspired Page View: **⚠️ BLOCKED / REQUIRES CONTENT & LAYOUT VALIDATION** (Excluded from V1 implementation; preserved for future validation).
  - **V1 Reading Architecture**: 100% focused on **Accessible Verse-Flow Mode**, using subtle page boundary dividers to preserve physical page spatial awareness.

---

## 4. Content Integrity & Explicit Tanzil Attribution Requirements

The verified Tanzil Quran text is licensed under Creative Commons Attribution 3.0 (CC BY 3.0). The NOOR architecture establishes explicit engineering requirements:
1. **Dedicated Content & Licensing Section**:
   > **NOOR must include a dedicated Content & Licensing section that contains the required Tanzil attribution, copyright/license information, and Tanzil link (`tanzil.net`).**
2. **Text Integrity Preservation**:
   > **Quran text integrity must be preserved; application UI formatting must not modify the underlying licensed text content.**

---

## 5. Home Screen Density & Ergonomic Audit

### 5.1 Comparative Analysis: Approach A vs. Approach B

| Evaluation Dimension | Approach A: High-Density Utility Dashboard | Approach B: Calmer Sanctuary Home (Approved) |
| :--- | :--- | :--- |
| **Visual Atmosphere** | Busy, utilitarian, reminiscent of commercial transit or alarm apps. | Serene, unhurried, focused on personal worship and reflection. |
| **Cognitive Load** | High: 5 prayer times, countdown, Qibla button, notification toggles, and reading hero competing for focus. | Low: Next prayer name, countdown, subtle 5-dot track, continue reading, daily reflection. |
| **Ergonomic Hierarchy** | Cluttered thumb targets; high risk of mis-taps. | Spacious, deliberate touch targets (minimum 48×48dp). |
| **Feature Boundary** | Blurs lines between Home and Prayer & Qibla tab. | Clean separation: Home provides high-level orientation; deep prayer tools live in Tab 3. |

### 5.2 Recommendation
**Adopt Approach B (Calmer Sanctuary Home)**. Remove all Qibla and notification utility buttons from the Home screen; consolidate them inside Tab 3 (**Prayer & Qibla**).

---

## 6. Location & Prayer Calculation Architecture Audit

### 6.1 What Happens When Precise Location is Unavailable?
The V1 architecture clearly distinguishes:
1. **Automatic Location Acquisition**: Local hardware GPS acquisition via `geolocator`. Zero coordinates are transmitted over the network.
2. **Permission Denied**: System prompt declined by user.
3. **GPS / Location Unavailable**: Device sensor hardware missing or disabled.
4. **Manual Location Selection**: Direct user selection of country/city or coordinate entry.
5. **Timezone Determination**: Read directly from native device clock (`DateTime.now().timeZoneOffset`), ensuring carrier-managed DST synchronization.
6. **Prayer Calculation Location**: Coordinates passed to `adhan_dart` locally in memory.

### 6.2 Re-Evaluation of Capital Fallback
> **If automatic location is unavailable or denied, NOOR should provide a clear manual location-selection path rather than silently substituting an arbitrary capital city.**

- **Rationale**: Silent fallback to a capital city can produce materially inaccurate prayer times for users residing outside that city (often differing by 15–30+ minutes).
- **Status**: **⚠️ OPEN / REQUIRES FINAL PRODUCT DECISION**.
  - A 2,000-city offline database remains **❌ REJECTED** (APK bloat, DST sync maintenance).
  - Silent automatic substitution of capital cities is **prohibited**.
  - Manual location selection UI is the primary fallback path when GPS is unavailable.

---

## 7. Adhan Audio Licensing Investigation

### 7.1 Licensing Reality & Policy
> **NO third-party Adhan recording will be bundled with NOOR unless its exact redistribution license and permissions are explicitly verified.**

If an Adhan recording is evaluated in the future, verification must confirm:
1. Recording copyright ownership.
2. Exact license grant.
3. Redistribution permission.
4. Commercial-use compatibility where applicable.
5. Mobile application binary (APK/IPA) bundling permission.

### 7.2 V1 Approved Strategy
- **Default Notification Behavior**: Native OS notification sound/chime with rich localized text alerts.
- **Persistent Floating Audio Mini-Player**: Approved UI direction for verified, cleared Quran recitation audio.

---

## 8. Information Architecture & Settings Accessibility

### 8.1 The 4-Tab Core
NOOR eliminates the generic "Tools" concept entirely:
```
┌────────────────────────────────────────────────────────────────────────┐
│                        NOOR 4-TAB NAVIGATION                           │
│                                                                        │
│   [ ⌂ Home ]     [ 📖 Qur'an ]     [ ⏱ Prayer & Qibla ]  [ 📿 Remembrance ] │
└────────────────────────────────────────────────────────────────────────┘
```

### 8.2 Settings Accessibility UX Requirement
> **Settings must remain reasonably reachable from every major application context without requiring the user to navigate all the way back to Home first.**

- *Implementation*: Accessible via a consistent Top App Bar action (`⚙`) across main contexts, keeping the primary bottom navigation strictly locked to the 4 spiritual destinations. No 5th tab is added.

---

## 9. Baseline Testing & Verification Scope

The current analyzer and test results:
- `flutter analyze --no-pub` → 0 issues.
- `flutter test --no-pub` → 48/48 tests passing.

> **The existing analyzer/test results establish a healthy pre-implementation baseline. Once UI implementation begins, new widget, interaction, accessibility, and regression tests must be added for the newly implemented surfaces.**

---

## 10. Revised Competitor Pattern Decision Log

| Pattern Observed | Origin App | Decision | Architectural Rationale & NOOR Adaptation |
| :--- | :--- | :--- | :--- |
| **Proprietary Font Bundling** | Ayah (KFGQPC) | **❌ NOT CLEARED for V1** | Current evidence does not establish redistribution rights for required assets. NOOR adopts **Amiri Quran** (SIL OFL 1.1) candidate. |
| **Exact 15-Line Madinah Mushaf** | Ayah, Quran.com | **❌ NOT CLEARED for V1** | Currently verified dataset lacks line-level layout data, and required font/layout redistribution rights are not established. |
| **Generic "Tools" / "More" Tab** | Muslim Pro | **❌ REJECTED** | Degrades sacred features into an unorganized junk drawer. NOOR establishes **Tab 4: Remembrance (الذِّكْر)**. |
| **2,000-City Offline SQLite DB** | Various | **❌ REJECTED** | Bloats APK size, causes DST sync errors, and misses small towns. |
| **Silent Capital City Fallback** | Various | **⚠️ OPEN / REQUIRES DECISION**| Silent substitution causes prayer inaccuracies; manual selection path required when GPS is unavailable. |
| **Bundling Copyrighted Adhans** | Various | **❌ NOT CLEARED for V1** | Prohibited unless exact redistribution license is verified. V1 uses **native system notification chimes**. |
| **Streaks & Competitive Flames** | Tarteel | **❌ REJECTED** | Induces vanity and spiritual anxiety. NOOR uses **quiet personal completion indicators** without numbers or shame alerts. |
| **Verse-Flow Dynamic Type** | Modern Readers | **✅ APPROVED as Sole V1 Mode** | Universal accessibility for all age groups; scalable up to ~200% font size without layout clipping. |
| **Mushaf-Inspired Page View** | Various | **⚠️ BLOCKED / REQUIRES VALIDATION** | Excluded from V1 implementation until dynamic page-fitting and viewport overflow algorithms are tested. |
| **Contextual Share Card Generator** | Ayah | **✅ APPROVED** | Invoked directly from Ayah, Hadith, or Dhikr cards with verified citations. |
