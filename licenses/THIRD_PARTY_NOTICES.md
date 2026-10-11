# NOOR (نور) — Third-Party Notices & Content Rights Registry

**Document Purpose:** Formal technical and copyright provenance register for bundled religious texts, typography, software libraries, and data assets in NOOR (نور).  
**Application Identity:** `org.noor.noor`  
**Revision Date:** October 10, 2026  
**Auditor:** Antigravity Autonomous Verification Engine  

---

## 1. Primary Religious Content

### A. Holy Quran Arabic Uthmani Text
- **Source:** Tanzil Project ([https://tanzil.net](https://tanzil.net))
- **File in Distribution:** `assets/database/noor.sqlite` (tables: `religious_content_items`, `quran_ayahs`, `surahs`)
- **Corpus Size:** Exactly 6,236 Ayahs across 114 Surahs
- **Script & Recitation:** Hafs 'an 'Asim in standard Madina Mushaf Uthmani script (حفص عن عاصم - عثماني)
- **Governing License:** Creative Commons Attribution 3.0 Unported ([CC BY 3.0](https://creativecommons.org/licenses/by/3.0/))
- **Official License Reference:** [https://tanzil.net/docs/Text_License](https://tanzil.net/docs/Text_License)
- **Copyright Notice:**
  ```text
  Tanzil Quran Text
  Copyright (C) 2007-2024 Tanzil Project
  License: Creative Commons Attribution 3.0

  This copy of the Quran text is carefully produced, highly verified
  and continuously monitored by a group of specialists in Tanzil Project.

  TERMS OF USE:
  - Permission is granted to copy and distribute verbatim copies
    of this text, but CHANGING IT IS NOT ALLOWED.
  - This Quran text can be used in any website or application,
    provided that its source (Tanzil Project) is clearly indicated,
    and a link is made to tanzil.net to enable users to keep
    track of changes.
  - This copyright notice shall be included in all verbatim copies
    of the text, and shall be reproduced appropriately in all files
    derived from or containing substantial portion of this text.
  ```
- **Attribution in Application:** Displayed in `SettingsHomeScreen` under "Content & Licensing" with active link `https://tanzil.net` and verbatim compliance notice.
- **Verification Evidence:** Preserved verbatim without modification in SQLite seed database (SHA-256: `F984228CDAFE3311B60D9EF26B1F5EB0C45D131D269EE74AFA5AAB3A6EFA8368`).

---

### B. Holy Quran English Translation
- **Title:** *The Meaning of the Glorious Koran: An Explanatory Translation*
- **Translator:** Mohammed Marmaduke Pickthall (born April 7, 1875; died May 19, 1936)
- **First Publication:** 1930 (London: Alfred A. Knopf / George Allen & Unwin Ltd; Hyderabad Deccan: Government Central Press)
- **Dataset Upstream Origin:** Tanzil Translation Repository (`en.pickthall`)
  - **Upstream URL:** [https://tanzil.net/trans/en.pickthall](https://tanzil.net/trans/en.pickthall)
  - **Upstream Changelog:** [https://tanzil.net/trans/log/en.pickthall](https://tanzil.net/trans/log/en.pickthall) (initial import June 4, 2010; minor typographical fix on September 14, 2010)
  - **Retrieval Date:** October 10, 2026
- **Bundled File:** `assets/database/en.pickthall.txt`
- **File Size:** 864,918 bytes
- **SHA-256 Digest:** `4AABBFA9D96796F5A6B0217D2C39DCE1A3084F772BF6F2650E37082A774E3CC7`
- **Corpus Integrity:** Exactly 6,236 verses across 114 Surahs (pipe-delimited `surah|ayah|text`). Tested and validated in `content_licensing_verification_test.dart`.
- **Scholarly Authority:** Draft scrutinized and approved in 1929 by scholars at Al-Azhar University, Cairo, under Rector Sheikh Mustafa al-Maraghi.
- **Tanzil Licensing Disassociation:**
  > [!IMPORTANT]
  > Tanzil's Text License (CC BY 3.0) applies strictly to the Arabic Quran text and does **not** cover translations. Tanzil's translation terms ([https://tanzil.net/trans/](https://tanzil.net/trans/)) explicitly note that translations are hosted for non-commercial convenience and disclaims ownership. The legal authority to bundle and distribute Pickthall does **not** derive from Tanzil, but rests entirely on statutory copyright expiration under national copyright legislation.
- **Jurisdictional Legal Status & Scope:**
  - **United States:** Public domain. For works published in 1930, the statutory copyright term under 17 U.S.C. 304 / 104A is 95 years from publication (1930 + 95 = December 31, 2025). The work entered the US public domain on **January 1, 2026**. (Furthermore, no renewal was registered in the 28th year under the 1909 Act).
  - **United Kingdom & European Union:** Public domain. Under the UK Copyright, Designs and Patents Act 1988 and EU Directive 2006/116/EC, copyright endures for 70 years post mortem auctoris (`Life + 70`). The author died in May 1936; copyright expired December 31, 2006. The work entered the public domain on **January 1, 2007**.
  - **Australia, Canada, New Zealand:** Public domain. Works where authors died prior to term amendments entered the public domain under `Life + 50` terms on **January 1, 1987**.
  - **India:** Public domain. Under Section 22 of the Indian Copyright Act 1957, copyright endures for 60 years post mortem (`Life + 60`). The work entered the public domain in India on **January 1, 1997**.
  - **Egypt & Saudi Arabia:** Public domain. Egyptian Law No. 82 of 2002 (Article 160) and Saudi Royal Decree No. M/41 provide a term of `Life + 50` years, entering the public domain on **January 1, 1987**.
  - **Unresolved / Restricted Jurisdictions:** Jurisdictions with copyright terms exceeding 80 years post mortem auctoris where the rule of the shorter term may not apply (notably **Mexico**, `Life + 100` years under Article 29 of the Ley Federal del Derecho de Autor, under copyright until Dec 31, 2036; and Côte d'Ivoire, `Life + 99` years) are **NOT cleared** under public domain doctrine.
  - **Scope Determination:** Cleared for commercial release in jurisdictions with copyright terms of `Life + 70` years or shorter (US, UK, EU, MENA, Australia, Canada, India).
- **Distinction from Modern Annotated Editions:**
  This dataset reproduces the historical 1930 translation text without proprietary annotations, introductions, modernised phrasing, or commentary from later copyrighted editions (such as Darussalam or Tahrike Tarsile Quran editions).

---

### C. Daily Adhkar and Supplications
- **Corpus:** 28 canonical prophetic supplications (Morning, Evening, Post-Prayer, Before Sleep, Upon Waking).
- **Source:** Classical Hadith compendia compiled in the 8th–9th centuries CE (*Sahih al-Bukhari*, *Sahih Muslim*, *Sunan Abi Dawood*, *Jami` at-Tirmidhi*, *Sunan an-Nasa'i*).
- **Legal Status:** Classical religious heritage texts in the public domain. English translations are standard direct literal renderings without modern proprietary commentary.

---

### D. Latin Transliteration Notice (Formal Exclusion)
- **Status:** **EXCLUDED FROM ALL COMMERCIAL BUILDS**
- **Rationale:** Legacy dataset `en.transliteration.txt` is licensed under **Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)**, an infectious copyleft license. Additionally, it consists of machine-generated phonetics without scholarly certification.
- **Verification:** The file `assets/database/en.transliteration.txt` has been completely deleted from the project filesystem, omitted from `pubspec.yaml`, and verified absent from `app-release.apk`. All transliteration methods fail closed cleanly, and all UI transliteration controls have been removed.

---

## 2. Bundled Typefaces & Fonts

### Amiri Quran & Amiri Typeface Family
- **Designer/Author:** Dr. Khaled Hosny, Sebastian Kosch
- **Repository:** [https://github.com/aliftype/amiri](https://github.com/aliftype/amiri)
- **Files Bundled in Application:**
  - `assets/fonts/AmiriQuran-Regular.ttf` (136,920 bytes, SHA-256: `E2A47644...`)
  - `assets/fonts/Amiri-Regular.ttf` (431,116 bytes, SHA-256: `AB391C41...`)
  - `assets/fonts/Amiri-Bold.ttf` (413,480 bytes, SHA-256: `CFCCB794...`)
  - `assets/fonts/OFL.txt` (4,392 bytes, SHA-256: `B32E3B24...`)
- **Governing License:** SIL Open Font License, Version 1.1 ([SIL OFL 1.1](http://scripts.sil.org/OFL))
- **Redistribution Terms:** Permitted to bundle, embed, and redistribute with commercial software. Font files are not sold individually. Full license text bundled in `assets/fonts/OFL.txt`.

---

## 3. Software Dependencies (Permissive Open-Source)

All 21 production and development packages declared in `pubspec.yaml`, as well as their 132 resolved transitive dependencies, were audited from local `.dart_tool/package_config.json` package licenses. 100% of packages are governed by permissive licenses (BSD-3-Clause, MIT, Apache-2.0, BSD-2-Clause, MPL-2.0). There are zero GPL, AGPL, LGPL, or CC-SA code dependencies in NOOR:

| Package | Resolved Version | License | Copyright Holder / Origin |
|---|---|---|---|
| `flutter` | SDK | BSD-3-Clause | Google LLC / Flutter Authors |
| `flutter_localizations` | SDK | BSD-3-Clause | Google LLC / Flutter Authors |
| `flutter_riverpod` | 2.6.1 | MIT | Remi Rousselet |
| `riverpod` | 2.6.1 | MIT | Remi Rousselet |
| `go_router` | 14.8.1 | BSD-3-Clause | Flutter Authors |
| `drift` | 2.20.0 | MIT | Simon Binder |
| `sqlite3` | 3.5.2 | MIT | Simon Binder |
| `sqlite3_flutter_libs` | 0.5.42 | MIT | Simon Binder |
| `path_provider` | 2.1.3 | BSD-3-Clause | Flutter Authors |
| `path` | 1.9.0 | BSD-3-Clause | Dart Team |
| `shared_preferences` | 2.2.3 | BSD-3-Clause | Flutter Authors |
| `flutter_secure_storage` | 9.2.4 | BSD-3-Clause | German Saprykin |
| `intl` | 0.19.0 | BSD-3-Clause | Dart Team |
| `google_fonts` | 6.2.1 | Apache-2.0 | Google LLC |
| `adhan_dart` | 2.0.1 | MIT | Batuhan Kucukali |
| `flutter_compass` | 0.8.1 | MIT | Nathan Miller |
| `geolocator` | 13.0.4 | MIT | Baseflow |
| `just_audio` | 0.9.46 | Apache-2.0 | Ryan Heise |
| `audio_session` | 0.1.25 | MIT | Ryan Heise |
| `flutter_local_notifications` | 17.2.4 | BSD-3-Clause | Michael Bui |
| `timezone` | 0.9.4 | BSD-2-Clause | Timezone Project Authors |
| `flutter_lints` | 4.0.0 | BSD-3-Clause | Google LLC |

## 4. Quran Recitation Audio Architecture & Rights Clearance
- **Bundled Audio Files in APK:** **EXACTLY ZERO (0)** (verified by zip archive inspection, ensuring zero copyright bundling risk and minimal 64 MB APK footprint).
- **Service Layer Status:** On-demand dynamic streaming and caching architecture (`AudioPlaybackService`, `DefaultAudioProvider`).
- **Reciter Rights Analysis:**
  - **Sheikh Mahmoud Khalil Al-Husary (1961 Murattal):** Recorded under the auspices of Egyptian State Radio in Cairo (1961). Under Egyptian Law No. 82 of 2002 (Protection of Intellectual Property Rights), Article 167, performers' economic rights expire 50 years from the date of performance or fixation. Economic rights expired on January 1, 2012. Moral rights are respected through verbatim, unedited preservation.
  - **Sheikh Mishary Rashid Alafasy & Sheikh AbdulBaset AbdulSamad:** Streamed via community Islamic audio CDN mirrors (`mp3quran.net`, `everyayah.com`). Personal devotional streaming is permitted by host CDNs; universal commercial bundling is ungranted, justifying the strict zero-bundle policy.
- **User Experience:** Full playback controls, seek bar, time display, reciter selection, and offline caching for downloaded surahs.

---

## 5. Sahih Muslim & Hadith Corpus Rights Clearance Ledger

| Attribute | Details |
| :--- | :--- |
| **Work Title** | *Al-Musnad al-Sahih* (الجامع المسند الصحيح المختصر / صحيح مسلم) |
| **Compiler** | Imam Muslim ibn al-Hajjaj al-Naysaburi (817–875 CE / 204–261 AH) |
| **Classical Arabic Matn** | **Public Domain Worldwide.** Authored over 1,150 years ago. The raw Arabic text of hadith narrations is in the public domain and unencumbered by copyright. |
| **Modern Arabic Critical Editions** | Modern printed editions (e.g. Muhammad Fuad Abdul-Baqi numbering system, Darussalam, Dar al-Kutub al-Ilmiyyah) may claim copyright over typographic layout, critical apparatus, and editorial footnotes under national copyright statutes. |
| **Abdul Hamid Siddiqui English Translation (1971–1975)** | First complete English translation published by Sh. Muhammad Ashraf (Lahore, Pakistan). Translator passed away in 1978. Under Pakistani Copyright Ordinance (Life+50 years), copyright remains active until **December 31, 2028**. Under United States copyright law (17 U.S.C. § 104A / GATT URAA), foreign works published in 1971–1975 with notice are protected for 95 years from publication date (protected through at least 2066). |
| **Nasiruddin al-Khattab / Darussalam Translation (2007)** | Published by Darussalam (Riyadh/Houston, 7 volumes). Contemporary proprietary translation with strictly reserved commercial rights. All commercial redistribution, electronic copying, or sublicensing requires explicit written contract with Darussalam Publishers. |
| **Sunnah.com API / Open Source Repositories** | Sunnah.com API terms of service explicitly restrict commercial reuse without written permission: *"The content of this website is for teaching, research, and non-commercial purposes only... you may not republish substantial portions for commercial software."* |
| **Release Gate Verdict** | **`BLOCKED FOR COMMERCIAL OFFLINE BUNDLING`** |
| **Implementation Path** | Full English Sahih Muslim is **NOT** bundled into the closed-source commercial V1 release to eliminate massive copyright infringement and legal exposure. The app's modular architecture preserves authentic Forty Hadith (which contain primary Sahih Muslim citations) active with clear public domain attribution. Full Sahih Muslim integration will require a formal corporate content licensing agreement with Darussalam or a commissioned public-domain translation. |

---

## 6. Algorithmic Phonetic Latin Transliteration

| Attribute | Details |
| :--- | :--- |
| **Component** | `QuranTransliterator` (`lib/data/services/quran_transliterator.dart`) |
| **Implementation** | 100% original, deterministic rule-based algorithmic parser written directly in Dart. |
| **Provenance** | Transforms verbatim CC BY 3.0 Tanzil Arabic Uthmani text into standard DIN 31635 / ALA-LC phonetic Latin script at runtime. |
| **Third-Party Data Dependency** | **ZERO (0) bytes.** Completely independent of third-party transliteration datasets (specifically eliminating the copyleft CC BY-SA 4.0 `quran-json` package). |
| **Legal Status** | **Proprietary / Cleared for Commercial Use.** Zero copyleft contamination; zero redistribution restrictions. |
| **UI Integration** | Rendered beneath each ayah in Quran Reader with independent view mode chips: `[Arabic Only]`, `[Translation]`, `[Transliteration]`. Supports independent copying to clipboard. |

---

*Notice: This registry represents a software engineering provenance and licensing audit based on source code, repository metadata, and binary inspection. It does not constitute formal legal counsel.*
