# NOOR (نور) — Third-Party Notices & Content Rights Registry

This document provides formal legal notices, attribution, copyright information, and licensing terms for all bundled religious datasets, typefaces, software libraries, and assets distributed with NOOR.

---

## 1. Primary Religious Content

### A. Holy Quran Arabic Uthmani Text
- **Source:** Tanzil Project ([https://tanzil.net](https://tanzil.net))
- **File in Distribution:** `assets/database/noor.sqlite` (table `religious_content_items`, `quran_ayahs`)
- **Corpus Size:** 6,236 Ayahs across 114 Surahs
- **Recitation:** Hafs 'an 'Asim (حفص عن عاصم)
- **License:** Creative Commons Attribution 3.0 Unported ([CC BY 3.0](https://creativecommons.org/licenses/by/3.0/))
- **Attribution Notice:**
  > Quran Arabic text provided by the Tanzil Project (https://tanzil.net).
  > Distributed under the terms of Creative Commons Attribution 3.0 Unported License.
  > The Quran text in this application is preserved verbatim without alteration.
- **Commercial Redistribution Grant:** Permitted under CC BY 3.0 provided proper attribution and licensing notice are maintained and text integrity is strictly preserved.

---

### B. Holy Quran English Translation
- **Title:** *The Meaning of the Glorious Koran*
- **Author/Translator:** Mohammed Marmaduke Pickthall (1875–1936)
- **Year of First Publication:** 1930 (London: Alfred A. Knopf)
- **Source Dataset:** Tanzil Translation Repository (`en.pickthall`, [https://tanzil.net/trans/en.pickthall](https://tanzil.net/trans/en.pickthall))
- **Bundled File:** `assets/database/en.pickthall.txt`
- **File Size:** 864,918 bytes
- **SHA-256:** `4AABBFA9D96796F5A6B0217D2C39DCE1A3084F772BF6F2650E37082A774E3CC7`
- **Corpus Completeness:** Exactly 6,236 verses across 114 Surahs (pipe-delimited `surah|ayah|text`)
- **Copyright Status:** **PUBLIC DOMAIN Worldwide (100% Rights Cleared)**
  - Author passed away in May 1936 (>70 and >80 years post mortem auctoris, satisfying Berne Convention, UK, EU, US, and Egyptian copyright terms).
  - First published prior to 1978.
  - Scholarly certification: Historic translation scrutinized and approved by Al-Azhar scholars in Cairo.
- **Commercial Redistribution Grant:** Unrestricted worldwide commercial reuse, reproduction, modification, and offline packaging with zero royalties, zero copyleft obligations, and zero licensing restrictions.

---

### C. Daily Adhkar and Supplications
- **Corpus:** 28 canonical prophetic supplications (Morning, Evening, Post-Prayer, Before Sleep, Upon Waking).
- **Source:** Canonical Hadith collections (*Sahih al-Bukhari*, *Sahih Muslim*, *Sunan Abi Dawood*, *Jami` at-Tirmidhi*, *Sunan an-Nasa'i*).
- **Texts & References:** Public domain prophetic hadith texts verified against Darussalam and HadeethEnc scholarly references. English renderings are standard literal translations of public domain religious invocations.
- **Commercial Redistribution Grant:** Unrestricted.

---

### D. Latin Transliteration Notice (Formal Exclusion)
- **Status:** **EXCLUDED FROM COMMERCIAL RELEASE BUILDS**
- **Rationale:** Legacy transliteration datasets sourced from `quran-json` carry **Creative Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0)** copyleft terms, contain uncertified machine-generated phonetic errors, and are subject to Tanzil non-commercial legacy disclaimers.
- **Remediation Action:** The asset `assets/database/en.transliteration.txt` has been completely removed from application packaging and binary distribution. All transliteration queries fail closed safely, and the user interface presents verified Arabic Uthmani text with the cleared Marmaduke Pickthall English translation.

---

## 2. Bundled Typefaces & Fonts

### Amiri Quran & Amiri Typeface Family
- **Designer/Author:** Khaled Hosny, Sebastian Kosch
- **Files Bundled:**
  - `assets/fonts/AmiriQuran-Regular.ttf`
  - `assets/fonts/Amiri-Regular.ttf`
  - `assets/fonts/Amiri-Bold.ttf`
  - `assets/fonts/OFL.txt`
- **License:** SIL Open Font License, Version 1.1 ([SIL OFL 1.1](http://scripts.sil.org/OFL))
- **Commercial Redistribution Grant:** Permitted to bundle, embed, and distribute with closed-source commercial software so long as font files are not sold individually.

---

## 3. Software Dependencies (Permissive Open-Source)

All runtime software packages used by NOOR are licensed under permissive open-source licenses (MIT, BSD-3-Clause, Apache-2.0). There are zero GPL, AGPL, LGPL, or CC-BY-SA software dependencies in the production dependency tree:

| Package | Version | License | Upstream Origin |
|---|---|---|---|
| `flutter` | SDK | BSD-3-Clause | Google LLC / Flutter Authors |
| `flutter_localizations` | SDK | BSD-3-Clause | Google LLC / Flutter Authors |
| `flutter_riverpod` | ^2.5.1 | MIT | Remi Rousselet |
| `riverpod_annotation` | ^2.3.5 | MIT | Remi Rousselet |
| `go_router` | ^14.2.0 | BSD-3-Clause | Flutter Authors |
| `drift` | ^2.20.0 | MIT | Simon Binder |
| `sqlite3_flutter_libs` | ^0.5.24 | MIT | Simon Binder |
| `path_provider` | ^2.1.3 | BSD-3-Clause | Flutter Authors |
| `path` | ^1.9.0 | BSD-3-Clause | Dart Team |
| `shared_preferences` | ^2.2.3 | BSD-3-Clause | Flutter Authors |
| `flutter_secure_storage` | ^9.2.2 | BSD-3-Clause | German Saprykin |
| `intl` | ^0.19.0 | BSD-3-Clause | Dart Team |
| `google_fonts` | ^6.2.1 | Apache-2.0 | Google LLC |
| `adhan_dart` | ^2.0.1 | MIT | Batuhan Kucukali |
| `flutter_compass` | ^0.8.1 | MIT | Nathan Miller |
| `geolocator` | ^12.0.0 | MIT | Baseflow |
| `permission_handler` | ^11.3.1 | MIT | Baseflow |
| `audioplayers` | ^6.0.0 | MIT | Blue Fire / Luan Nico |
| `flutter_local_notifications` | ^17.2.1 | BSD-3-Clause | Michael Bui |
| `timezone` | ^0.9.3 | BSD-3-Clause | Dart Team |
| `equatable` | ^2.0.5 | MIT | Felix Angelov |
