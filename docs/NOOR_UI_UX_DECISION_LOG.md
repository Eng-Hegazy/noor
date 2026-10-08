# NOOR (نور) — Executive UI/UX Decision Log & Licensing Ledger (Revision 4)

**Author**: Senior Product Designer & Mobile UI/UX Architect  
**Project**: NOOR (نور) — Free, Global, Offline-First Islamic Application  
**Status**: Final Pre-Implementation Correction Pass Complete — **Awaiting Implementation Approval**  
**Date**: October 2026  

---

## 1. Executive Summary

This document serves as the formal decision log and legal licensing ledger for the NOOR UI/UX pre-implementation audit. It records the final, verified status of all architectural choices, legal intellectual property investigations, and visual identity standards into an actionable reference for leadership and engineering.

---

## 2. Definitive Product Decisions Ledger

| Decision | Status | Final Decision & Specification |
| :--- | :--- | :--- |
| **Quran Typeface** | **✅ APPROVED (Candidate)** | **Approved Quran Typeface: Amiri Quran (SIL OFL 1.1)**. Suitable for bundling under OFL 1.1 Section 2, provided the exact distributed font file remains covered by that license and NOOR complies with all license and notice requirements. The currently verified Amiri licensing information does not establish "Amiri" as a Reserved Font Name; exact font file/version to be verified and recorded upon asset import. *(Does not constitute legal advice.)* |
| **KFGQPC Font** | **❌ NOT CLEARED** | **Prohibited for V1**. The existence of KFGQPC font resources does not by itself establish that NOOR has redistribution rights for the exact assets required by the application. |
| **Verse-Flow Default** | **✅ APPROVED** | **Accessible Verse-Flow Mode is the sole active reading mode for V1**. Guarantees accessibility, Dynamic Type scaling (~200% scaling where technically applicable), and single-column thumb scrolling. |
| **Exact 604-Page Mushaf** | **❌ NOT CLEARED** | **Prohibited for V1**. Exact Madinah Mushaf reproduction is NOT CLEARED for NOOR V1 because the currently verified NOOR dataset does not provide the required exact line-level layout data, and the required external font/layout assets and redistribution permissions have not yet been established. |
| **Mushaf Page View** | **⚠️ OPEN / REQUIRES VALIDATION** | **Blocked from V1 Implementation**. Requires layout validation across varied mobile viewports before it can be responsibly built. |
| **Navigation Shell** | **✅ APPROVED** | **4-Tab Core: `[ Home | Qur'an | Prayer & Qibla | Remembrance ]`**. Eliminates generic "Tools" junk drawer; provides dedicated sanctuary for devotions. |
| **Settings Reachability** | **✅ APPROVED** | **Settings reachable from Home and major contexts** via Top App Bar (`⚙`) without requiring the user to navigate all the way back to Home first. No 5th tab added. |
| **Home Architecture** | **✅ APPROVED** | **Approach B (Calmer Home)**: Exactly 3 serene cards (Minimal Prayer Timeline, Continue Reading, Daily Sunnah). Qibla and notifications moved to Prayer tab. |
| **Location Fallback** | **⚠️ OPEN / REQUIRES FINAL DECISION**| **If automatic location is unavailable or denied, NOOR should provide a clear manual location-selection path rather than silently substituting an arbitrary capital city**, which causes material prayer inaccuracies. |
| **Adhan Audio** | **✅ APPROVED (V1 Default)** | **Native OS notification sound/chime and text alerts**. NO third-party Adhan recording will be bundled with NOOR unless its exact redistribution license and permissions are explicitly verified. |
| **Accessibility Claim** | **✅ APPROVED** | **"Designed toward WCAG 2.1 AAA contrast targets where applicable"**. Accurate, precise engineering standard without overstatement. |
| **Brand Identity** | **✅ APPROVED** | **Parchment & Pine Palette with static vector signatures**. Watermarks completely banned from app reading screens. |
| **Share Cards** | **✅ APPROVED** | **Contextual Action Sheet**. 1:1 and 9:16 museum-grade typographic cards with mandatory Tanzil CC BY 3.0 attribution. |

---

## 3. Implementation Gate: Major UI Area Classification

```
┌────────────────────────────────────────────────────────────────────────┐
│                        IMPLEMENTATION GATE                             │
│                                                                        │
│   [ 🟢 GREEN: Ready ]     [ 🟡 YELLOW: Validation ]     [ 🔴 RED: Blocked ] │
└────────────────────────────────────────────────────────────────────────┘
```

### 🟢 GREEN — Approved for V1 (Ready for Implementation)
- **Verse-Flow Quran Reader**: Single-column vertical flow with page boundary dividers.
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

## 4. Legal & Intellectual Property Compliance Matrix

| Asset / Content | Proposed Source | License / Terms | Distribution Status | Mitigation / Path Forward |
| :--- | :--- | :--- | :--- | :--- |
| **Quran Text** | Tanzil Project (`quran-uthmani.txt`) | Creative Commons Attribution 3.0 (CC BY 3.0) | **✅ APPROVED** | Bundled in `noor.sqlite`; dedicated Content & Licensing section required with link to `tanzil.net`; text integrity strictly preserved. |
| **Quran Font** | Amiri Quran (Dr. Khaled Hosny) | SIL Open Font License 1.1 | **✅ APPROVED (Candidate)** | Suitable for binary distribution under Section 2; exact font file/version to be verified; notice and license preserved in app. |
| **Secondary Quran Font** | Scheherazade New (SIL International) | SIL Open Font License 1.1 | **✅ APPROVED (Backup)** | Permitted for binary distribution as fallback or alternative rendering engine. |
| **KFGQPC Font** | King Fahd Glorious Quran Complex | Proprietary EULA | **❌ NOT CLEARED** | Prohibited for V1; requires verification of redistribution permissions for application binaries. |
| **UI Arabic Font** | IBM Plex Sans Arabic | SIL Open Font License 1.1 | **✅ APPROVED** | Modern, highly legible neutral Naskh for interface labels. |
| **UI Latin Font** | Plus Jakarta Sans | SIL Open Font License 1.1 | **✅ APPROVED** | Clean geometric sans-serif for numbers, prayer times, and English text. |
| **Adhan Audio** | Third-Party / Broadcast | Proprietary / Commercial Broadcast | **❌ NOT CLEARED** | Prohibited unless exact redistribution license is verified. V1 defaults to native OS notification chimes. |
| **Hadith Text** | Forty Hadith An-Nawawi (Verified Subset) | Public Domain Islamic Heritage | **✅ APPROVED** | Verified classical text with authentic grading citations. |

---

## 5. Scope Guard & Technical Integrity Verification

- **Zero AI**: Strictly 0 AI/LLM components across V1, V2, and V3.
- **Zero Accounts**: No authentication or user data collection.
- **Zero Tracking / No Ads**: 100% private, 100% offline.
- **Analyzer Status**: `flutter analyze --no-pub` → 0 issues.
- **Test Suite Status**: `flutter test --no-pub` → 48/48 tests passed.
- **Baseline Testing Statement**:
  > **The existing analyzer/test results establish a healthy pre-implementation baseline. Once UI implementation begins, new widget, interaction, accessibility, and regression tests must be added for the newly implemented surfaces.**
- **Production Code Status**: 0 lines of production code modified (`lib/` untouched).
- **Readiness State**: Architectural specification complete; awaiting explicit product approval before code implementation.
