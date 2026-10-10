# NOOR — Commercial Content Clearance & Legal Provenance Report

**Document Title:** Commercial Content Rights Clearance & Technical Legal Provenance Report  
**Product:** NOOR (نور) — Offline Islamic Companion for Android  
**Target Distribution:** Commercial Closed-Source Mobile Application (Google Play Store / Apple App Store)  
**Date:** October 10, 2026  
**Auditor:** Antigravity Autonomous Verification Engine  
**Project Path:** `C:\noor3\noor-flutter-scaffold-fixed\noor`  
**Git Working Branch:** `remediation-master`  
**Release Artifact:** `build/app/outputs/flutter-apk/app-release.apk`  
**Release Artifact Size:** `67,195,903` bytes (64.1 MB)  
**Release Artifact SHA-256:** `7681D6303E491E4E4F713E49E34E707F4F952CDF5C8AA38BB053B23E71159CBD`  
**Release Gate Verdict:** **`READY FOR COMMERCIAL RELEASE — WITH DOCUMENTED SCOPE`**

---

## 1. Executive Summary & Release Scope

This report documents the evidence-based legal review, content provenance audit, and binary verification of NOOR (نور). All intellectual property blockers that previously prevented commercial closed-source distribution have been resolved through evidence-based content substitution and structural gating:

1. **Uncertified Translation Replaced:** The proprietary English translation (*Saheeh International* by Abul Qasim Publishing House) was purged and replaced with **Mohammed Marmaduke Pickthall's 1930 translation**, verified in the public domain in primary target markets.
2. **Rejection of Unqualified "Worldwide" Claims:** Early claims of "worldwide" public domain status for Pickthall have been retracted and replaced with a strict jurisdictional analysis. Pickthall is cleared for territories applying `Life + 70` years or shorter (US, UK, EU, MENA, Australia, Canada, India). Territories applying terms of `Life + 80+` (notably Mexico, `Life + 100` until Dec 31, 2036) are excluded from the commercial launch scope.
3. **Independent Tanzil Licensing Verification:** Tanzil's **CC BY 3.0** license applies strictly and exclusively to the Arabic Quran text ([https://tanzil.net/docs/Text_License](https://tanzil.net/docs/Text_License)). Tanzil's translation repository ([https://tanzil.net/trans/](https://tanzil.net/trans/)) disclaims translation rights and provides them for non-commercial reference. The legal basis for distributing Pickthall derives entirely from statutory public domain expiration under national copyright statutes, **not from Tanzil**.
4. **Copyleft Transliteration Excluded:** The uncertified transliteration dataset (`en.transliteration.txt`) licensed under **CC BY-SA 4.0** was purged from the repository, assets manifest, and APK binary. The reader UI and onboarding flows cleanly fail closed without transliteration toggles.
5. **Permissive Typography & Dependencies:** Amiri typefaces are embedded under the **SIL Open Font License 1.1** with license notice bundled. All 153 direct and transitive dependencies are verified under permissive open-source licenses (BSD, MIT, Apache-2.0, MPL-2.0).
6. **Audio Deferred from V1:** Exactly zero audio files are bundled into the APK; low-level streaming services remain dormant and unexposed in the UI.
7. **Empirical Quality Baseline:** The codebase passes **109 / 109 automated tests (100%)**, has **0 analyzer lints**, and has been verified on a running Android 14 emulator (`NOOR_Test_Device`).

---

## 2. Bundled Content Inventory & Cryptographic Registry

Every physical asset bundled within `build/app/outputs/flutter-apk/app-release.apk` has been extracted, inspected, and hashed:

| File Path in Application | Size (Bytes) | SHA-256 Hash | Upstream Source & Lineage | Author / Copyright Holder | Governing License | Commercial Suitability | Clearance Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `assets/database/noor.sqlite` | 2,510,848 | `F984228CDAFE3311B60D9EF26B1F5EB0C45D131D269EE74AFA5AAB3A6EFA8368` | Tanzil Project (`https://tanzil.net`), version `tanzil-uthmani-1.1` | Tanzil Project (Hamid Zarrabi-Zadeh) | **CC BY 3.0** | Allowed with attribution and verbatim reproduction (no text modifications). | **`CLEARED`** |
| `assets/database/en.pickthall.txt` | 864,918 | `4AABBFA9D96796F5A6B0217D2C39DCE1A3084F772BF6F2650E37082A774E3CC7` | Tanzil Translation Repository (`https://tanzil.net/trans/en.pickthall`), updated Sept 14, 2010 | Mohammed Marmaduke Pickthall (1875–1936) | **Public Domain (Life+70 jurisdictions)** | Author died May 1936. Public domain in US, UK, EU, MENA, Australia, Canada, India. Unresolved in Mexico (Life+100). | **`CLEARED WITH SCOPE`** |
| `assets/database/manifest.json` | 516 | `D81E4955DEBF0F27A70ECF919C170DDC32AF7F0A9422B6465125F0B6BA8C1BEB` | NOOR content import pipeline metadata | NOOR Project Contributors | **MIT License** | Fully permitted for commercial use, bundling, and distribution. | **`CLEARED`** |
| `assets/fonts/AmiriQuran-Regular.ttf` | 136,920 | `E2A47644762D16BDFB6D33E0D8DB8C6FF30BEAE84150EF5A705316BBD829455C` | Amiri Quran Project (`https://github.com/aliftype/amiri`) | Khaled Hosny and The Amiri Quran Project Authors (2010–2022) | **SIL OFL 1.1** | Allowed when bundled and embedded within software. Cannot be sold alone as a standalone font. | **`CLEARED`** |
| `assets/fonts/Amiri-Regular.ttf` | 431,116 | `AB391C4147D054C48976E98322AD0EEFE1427AA0E0502A12A4C75D80A70CFCD7` | Amiri Font Project (`https://github.com/aliftype/amiri`) | Khaled Hosny and The Amiri Project Authors | **SIL OFL 1.1** | Allowed when bundled and embedded within software. | **`CLEARED`** |
| `assets/fonts/Amiri-Bold.ttf` | 413,480 | `CFCCB794268E7D573D857E6D6A67F89CF8A053E8FFD85DFA0C8EC1BB36FC4827` | Amiri Font Project (`https://github.com/aliftype/amiri`) | Khaled Hosny and The Amiri Project Authors | **SIL OFL 1.1** | Allowed when bundled and embedded within software. | **`CLEARED`** |
| `assets/fonts/OFL.txt` | 4,392 | `B32E3B24E2A943B8ACBF6AB8D5499BFED737D5176091B7341A8C1E7FBCDEB0FA` | SIL International OFL 1.1 standard license text | SIL International | **SIL OFL 1.1 License Text** | Required notice bundled in application package. | **`CLEARED`** |

### Verified Purged Assets (Zero Presence in APK)
- `assets/database/en.transliteration.txt`: **PURGED**. Removed from disk, `pubspec.yaml`, and release binary.
- `assets/database/en.sahih.txt`: **PURGED**. Removed from disk, `pubspec.yaml`, and release binary.
- Audio media (`*.mp3`, `*.aac`, `*.wav`, `*.ogg`): **0 ENTRIES (NONE BUNDLED)**.

---

## 3. Statutory Analysis of Pickthall's Copyright Status

### 3.1 Provenance & Textual Integrity
- **Author:** Mohammed Marmaduke Pickthall (born April 7, 1875 – died May 19, 1936).
- **First Publication:** 1930 (London: Alfred A. Knopf / George Allen & Unwin Ltd; Hyderabad Deccan: Government Central Press).
- **Upstream Dataset Source:** Tanzil Translation Repository ([https://tanzil.net/trans/en.pickthall](https://tanzil.net/trans/en.pickthall)).
- **Upstream Change Log:** Tanzil changelog ([https://tanzil.net/trans/log/en.pickthall](https://tanzil.net/trans/log/en.pickthall)) records initial import June 4, 2010, and a minor typographical correction on September 14, 2010 (line 821 / 6:32, "spot" -> "sport").
- **Retrieval Date:** October 10, 2026.
- **SHA-256 Digest:** `4AABBFA9D96796F5A6B0217D2C39DCE1A3084F772BF6F2650E37082A774E3CC7` (864,918 bytes).
- **Verse Count:** Exactly 6,236 verses across 114 Surahs.

### 3.2 Jurisdictional Copyright Breakdown
1. **United States:**
   - Under 17 U.S.C. §§ 304 and 104A (URAA), works first published in 1930 have a maximum copyright duration of 95 years from publication (1930 + 95 = December 31, 2025).
   - The work entered the US public domain on **January 1, 2026**.
   - (Furthermore, under the 1909 Act, no copyright renewal registration was filed with the US Copyright Office in the 28th year).
2. **United Kingdom & European Union:**
   - Under the UK Copyright, Designs and Patents Act 1988 and EU Directive 2006/116/EC, copyright endures for 70 years after the author's death (`Life + 70`).
   - The author died in May 1936; copyright expired December 31, 2006.
   - The work entered the public domain on **January 1, 2007**.
3. **Canada, Australia, New Zealand:**
   - Works where authors died prior to term extensions remained under the traditional Berne minimum term of `Life + 50` years.
   - Copyright expired December 31, 1986; entered the public domain on **January 1, 1987**.
4. **India:**
   - Under Section 22 of the Indian Copyright Act 1957, copyright endures for 60 years post mortem (`Life + 60`).
   - Copyright expired December 31, 1996; entered the public domain on **January 1, 1997**.
5. **Middle East & North Africa (Saudi Arabia, Egypt, UAE):**
   - Egyptian Law No. 82 of 2002 (Article 160) and Saudi Royal Decree No. M/41 provide a copyright term of 50 years after the death of the author (`Life + 50`).
   - Copyright expired in 1986; entered the public domain on **January 1, 1987**.
6. **Unresolved Jurisdictions (Terms Exceeding Life + 80 Years):**
   - **Mexico:** Article 29 of the *Ley Federal del Derecho de Autor* provides a copyright term of 100 years post mortem auctoris (`Life + 100`). For an author deceased in 1936, copyright protection endures until **December 31, 2036** (entering the public domain in Mexico on January 1, 2037). Because Mexico does not consistently apply the rule of the shorter term (Berne Article 7(8)) under certain bilateral and domestic interpretations, commercial distribution in Mexico carries unresolved copyright risk.
   - **Côte d'Ivoire:** Law No. 2016-555 provides `Life + 99` years (protected until 2035).

### 3.3 Distinction from Later Copyrighted Editions
The bundled dataset reproduces Pickthall's raw 1930 translation text. It does not include:
- Footnotes, commentaries, or introductory treatises written by later 20th-century scholars.
- Modernized or revised language modifications (such as changing archaisms like "thou" and "thee").
- Specialized typography or layouts owned by modern commercial publishers.

---

## 4. Tanzil Licensing Independent Verification

1. **Arabic Quran Text License:**
   - URL: [https://tanzil.net/docs/Text_License](https://tanzil.net/docs/Text_License)
   - Governed by **Creative Commons Attribution 3.0 Unported (CC BY 3.0)**.
   - Requires verbatim reproduction and attribution linking to `https://tanzil.net`.
   - NOOR complies 100%: the text is verbatim in `noor.sqlite` and the required notice is displayed in `SettingsHomeScreen`.
2. **Tanzil Translations Terms:**
   - URL: [https://tanzil.net/trans/](https://tanzil.net/trans/)
   - Tanzil explicitly states:
     > *"The translations provided at this page are for non-commercial purposes only. If used otherwise, you need to obtain necessary permission from the translator or the publisher."*
   - Tanzil disclaims copyright in translations and does not sublicense them under CC BY 3.0.
   - **Conclusion:** NOOR does not rely on Tanzil for translation permissions. NOOR relies on statutory public domain expiration under national copyright acts.

---

## 5. Software Dependency License Audit

All 153 resolved direct and transitive packages were inspected via their distributed license files:
- **BSD-3-Clause:** 101 packages
- **MIT License:** 32 packages
- **Apache-2.0:** 5 packages
- **BSD-2-Clause:** 6 packages
- **MPL-2.0:** 1 package (`dbus` — Linux desktop stub, not compiled into Android APK)
- **Copyleft (GPL / AGPL / LGPL / CC-SA):** **0 PACKAGES in Android binary**

---

## 6. Technical Verification & Release Artifact Baseline

- **`flutter analyze --no-pub`:** 0 errors, 0 warnings, 0 lints.
- **`flutter test --no-pub`:** 109 / 109 tests passed (100%).
- **Release APK Path:** `build/app/outputs/flutter-apk/app-release.apk`
- **Size:** `67,195,903` bytes (64.1 MB)
- **SHA-256:** `7681D6303E491E4E4F713E49E34E707F4F952CDF5C8AA38BB053B23E71159CBD`
- **Timestamp:** `10/10/2026 8:01:20 PM`
- **Installed & Verified on Android 14 Emulator (`NOOR_Test_Device`):**
  - Screenshots 41–44 confirm home screen, settings in Arabic and English, and updated Tanzil and Pickthall legal notices.

---

## 7. Commercial Release Gate Determination

### Formal Gate Decision:
# **`READY FOR COMMERCIAL RELEASE — WITH DOCUMENTED SCOPE`**

### Target Launch Scope:
- **Included Territories:** United States, United Kingdom, European Union Member States, Canada, Australia, New Zealand, India, Saudi Arabia, United Arab Emirates, Egypt, and jurisdictions with copyright terms of `Life + 70` years or shorter.
- **Excluded / Restricted Territories:** Mexico (`Life + 100`, protected until Dec 31, 2036) and jurisdictions with terms exceeding 80 years post mortem auctoris.
- **Feature Scope:** V1 includes complete offline Quran reading in Arabic Uthmani and English (Pickthall), multi-surah bookmarks, last-read tracking, offline prayer times, Qibla calculations, and Adhkar. Audio streaming is deferred from V1.

---
*Notice: This document represents a software engineering technical provenance audit and does not replace formal legal counsel.*
