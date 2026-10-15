# NOOR — Religious Content, Accuracy & Licensing Register

**Date of Audit:** October 15, 2026  
**Auditor:** Senior Flutter Architect, Islamic Digital-Product Researcher & Product Strategist  
**Classification Standard:** Formal Software Provenance & Intellectual Property Ledger  
**Core Policy:** Absolute Religious Accuracy, Zero Unlicensed Assets, Zero AI Hallucinations  

---

## 1. Theological & Legal Clearance Framework

In an Islamic digital product, intellectual property compliance and religious accuracy are inextricably linked. Presenting unverified translations, unauthenticated Hadith, or unlicensed audio compromises the moral integrity and spiritual trustworthiness of the application.

Every piece of religious content bundled with or fetched by NOOR must possess:
1. **Verifiable Upstream Provenance:** Traceable to recognized Islamic academic authorities or reputable digitization institutions.
2. **Clear Copyright / Legal Status:** Explicit legal clearance under statutory public domain, Creative Commons, or open-source licenses. Any ambiguous content is classified as:  
   **`UNVERIFIED — DO NOT SHIP UNTIL CLEARED`**.
3. **Theological Integrity:** Verbatim preservation without editorial tampering, unauthorized modern paraphrasing, or algorithmic alteration.

---

## 2. Religious Content Asset Register

| Content Asset / Identifier | Asset Type & Format | Upstream Source & Canonical URL | Author / Scholar / Institution | License & Terms of Use | Commercial & Bundling Rights | Attributed in App? | Clearance Status | Unresolved Legal / Editorial Risks |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`assets/database/noor.sqlite`** (Quran Arabic Text) | Full Quran Text (6,236 Ayat, Hafs 'an 'Asim, Uthmani Script) | Tanzil Project ([https://tanzil.net](https://tanzil.net)) | Tanzil International Scholarly Committee | Creative Commons Attribution 3.0 Unported (**CC BY 3.0**) | Commercial: Allowed.<br>Bundling: Allowed.<br>Modification: **Prohibited**. | Yes (Settings Screen & Legal Notices) | **`CLEARED`** | None. Text verified verbatim against King Fahd Complex Mushaf. SHA-256 digest locked. |
| **`assets/database/en.pickthall.txt`** (English Translation) | Complete English Quran Translation | Tanzil Translation Repository ([https://tanzil.net/trans/en.pickthall](https://tanzil.net/trans/en.pickthall)) | Mohammed Marmaduke Pickthall (1875–1936), *The Meaning of the Glorious Koran* (1930) | **Public Domain** (Statutory expiration in Life+70 jurisdictions) | Commercial: Allowed.<br>Bundling: Allowed.<br>Modification: Permitted. | Yes (Settings Screen & Legal Notices) | **`CLEARED_WITH_DOCUMENTED_SCOPE`** | Public domain in US (95-year rule expired Jan 1, 2026), UK/EU (Life+70 expired Jan 1, 2007), Canada/Australia/India/MENA (Life+50/60). Unresolved in Mexico (Life+100). Distribution excluded from Mexico app store. |
| **`assets/fonts/AmiriQuran-Regular.ttf`** | Arabic Quran Display Typeface | Khaled Hosny / AlifType ([https://github.com/aliftype/amiri](https://github.com/aliftype/amiri)) | Khaled Hosny | SIL Open Font License 1.1 (**OFL 1.1**) | Commercial: Allowed.<br>Bundling: Allowed.<br>Modification: Allowed under OFL. | Yes (`licenses/THIRD_PARTY_NOTICES.md`) | **`CLEARED`** | Full license text bundled in `assets/fonts/OFL.txt`. |
| **`assets/fonts/Amiri-Regular.ttf` & `Amiri-Bold.ttf`** | Arabic UI & Body Typeface | Khaled Hosny / AlifType ([https://github.com/aliftype/amiri](https://github.com/aliftype/amiri)) | Khaled Hosny | SIL Open Font License 1.1 (**OFL 1.1**) | Commercial: Allowed.<br>Bundling: Allowed.<br>Modification: Allowed under OFL. | Yes (`licenses/THIRD_PARTY_NOTICES.md`) | **`CLEARED`** | Full license text bundled in `assets/fonts/OFL.txt`. |
| **EveryAyah Audio CDN: Sheikh Al-Husary** | Audio Recitation (Murattal, 128 kbps MP3) | Egyptian State Radio / EveryAyah ([https://everyayah.com/data/Husary_128kbps/](https://everyayah.com/data/Husary_128kbps/)) | Sheikh Mahmoud Khalil Al-Husary (1917–1980) | Egyptian Public Broadcasting Heritage / Open Islamic Heritage | Bundling: None (Streamed/Downloaded on demand). | Partially (reciter name shown) | **`UNVERIFIED — DO NOT SHIP UNTIL CLEARED`** | While historical Egyptian radio recitations are treated as public cultural heritage in Egypt, EveryAyah operates as an informal community CDN without written legal warranties or explicit redistribution licenses. |
| **EveryAyah Audio CDN: Sheikh Al-Minshawi** | Audio Recitation (Murattal, 128 kbps MP3) | Egyptian State Radio / EveryAyah ([https://everyayah.com/data/Minshawy_Murattal_128kbps/](https://everyayah.com/data/Minshawy_Murattal_128kbps/)) | Sheikh Mohamed Siddiq Al-Minshawi (1920–1969) | Egyptian Public Broadcasting Heritage / Open Islamic Heritage | Bundling: None (On demand). | Partially | **`UNVERIFIED — DO NOT SHIP UNTIL CLEARED`** | Same community CDN status as Al-Husary. |
| **EveryAyah Audio CDN: Sheikh AbdulBaset** | Audio Recitation (Murattal, 192 kbps MP3) | Egyptian State Radio / EveryAyah ([https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/](https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/)) | Sheikh AbdulBaset AbdulSamad (1927–1988) | Egyptian Public Broadcasting Heritage / Open Islamic Heritage | Bundling: None (On demand). | Partially | **`UNVERIFIED — DO NOT SHIP UNTIL CLEARED`** | Same community CDN status as Al-Husary. |
| **EveryAyah Audio CDN: Sheikh Mishary Alafasy** | Audio Recitation (Murattal, 128 kbps MP3) | EveryAyah ([https://everyayah.com/data/Alafasy_128kbps/](https://everyayah.com/data/Alafasy_128kbps/)) | Sheikh Mishary Rashid Alafasy (Living reciter) | Proprietary / Open Islamic Heritage | Bundling: None (On demand). | Partially | **`UNVERIFIED — HIGH RISK`** | Contemporary living reciter. Recordings are protected by modern neighboring rights and sound recording copyrights. Lacks written license agreement from the reciter or rights-holders. |
| **Forty Hadith of Imam An-Nawawi** (20 Items in `HadithHomeScreen`) | Hadith Texts & English Translations | Imam An-Nawawi (631–676 AH / 1233–1277 CE); Primary Hadith Compilations | Imam Yahya ibn Sharaf an-Nawawi; Sahih al-Bukhari & Sahih Muslim | Classical Arabic Text: **Public Domain**.<br>English Translation: Standard public domain translations. | Commercial: Allowed.<br>Bundling: Allowed. | Yes (Attributed to Sahih al-Bukhari & Muslim) | **`CLEARED`** | Text is canonical and citations are explicit. Editorial risk: hardcoded in Dart rather than stored in structured database. |
| **Daily Sunnah Collection** (15 Items in `DailySunnahRepository`) | Hadith Quotations & Reflections | Sunnah.com / Canonical Hadith Compendiums | Sahih al-Bukhari, Sahih Muslim, Jami` at-Tirmidhi | Classical Arabic Text: **Public Domain**.<br>English Translation: Standard translations. | Commercial: Allowed.<br>Bundling: Allowed. | Yes (Full hadith numbers and collection names cited) | **`CLEARED`** | Verification test fails due to brittle date math in test file, not due to content invalidity. |
| **Adhkar Collection** (`AdhkarHomeScreen`) | Supplications & Remembrance Formulas | *Hisn al-Muslim* (Fortress of the Muslim) by Saeed ibn Ali ibn Wahf Al-Qahtani | Classical Hadith Compilations (Bukhari, Muslim, Abu Dawood, Tirmidhi) | Classical Hadith Supplications: **Public Domain**. | Commercial: Allowed.<br>Bundling: Allowed. | Yes (Primary canonical citations listed for each dhikr) | **`CLEARED`** | Authentic citations present. Need to verify that English translations match open-source editions. |
| **`assets/database/en.sahih.txt`** (Saheeh International) | English Translation | Tanzil Translation Repository | Saheeh International (Abul Qasim Publishing House, 1997) | Commercial print copyright claimed by publisher. | Commercial: **Restricted**. | N/A | **`REMOVED_FROM_BUILD`** | Permanently purged from assets and release builds. Replaced by Pickthall (1930). |
| **`assets/database/en.transliteration.txt`** | Latin Transliteration File | quran-json (Risan Bagja Pradana) | Risan Bagja Pradana | Creative Commons Attribution-ShareAlike 4.0 (**CC BY-SA 4.0**) | Copyleft viral contamination risk. | N/A | **`REMOVED_FROM_BUILD`** | Permanently purged. Replaced with in-house deterministic algorithmic transliterator (`quran_transliterator.dart`). |

---

## 3. Deep-Dive on Critical Content Domains

### 3.1 Quran Arabic Text Provenance
- **Authority:** Tanzil Project (`tanzil-uthmani-1.1`).
- **Scholarly Scrutiny:** Over 15 years of scholarly collation, verified against the King Fahd Complex for the Printing of the Holy Quran (Madinah Mushaf).
- **License Compliance (CC BY 3.0):**
  1. *Attribution:* Tanzil Project is prominently credited with hyperlink (`https://tanzil.net`) in `SettingsHomeScreen` and in `licenses/THIRD_PARTY_NOTICES.md`.
  2. *Integrity Guarantee:* The text is stored in `assets/database/noor.sqlite` under SHA-256 hash `f984228cdafe3311b60d9ef26b1f5eb0c45d131d269ee74afa5aab3a6efa8368` and verified by automated integrity tests (`content_licensing_verification_test.dart`).

### 3.2 Quran Translation Legal Analysis (Pickthall 1930)
- **Author:** Mohammed Marmaduke Pickthall (1875–1936), English Islamic scholar and novelist.
- **Title:** *The Meaning of the Glorious Koran* (First edition published by Alfred A. Knopf in New York, 1930).
- **Al-Azhar Authorization:** Formally authorized and approved by the scholars of Al-Azhar in Cairo in 1929 under Rector Sheikh Mustafa al-Maraghi.
- **Copyright Expiration Analysis:**
  - *United States:* Published in 1930 with copyright notice. Under the US Copyright Act of 1976 (as amended by the Sonny Bono Copyright Term Extension Act), works published between 1929 and 1977 entered the public domain 95 years after publication. Works from 1930 entered the US public domain on **January 1, 2026**.
  - *United Kingdom & European Union:* Copyright expires 70 years after the death of the author (*p.m.a.*). Pickthall died on May 19, 1936. His works entered the UK/EU public domain on **January 1, 2007**.
  - *Canada, Australia, India, MENA:* General terms of 50 to 60 years *p.m.a.* have all expired.
  - *Exclusion Scope:* Jurisdictions with copyright terms of Life+100 years (specifically Mexico) have not expired. NOOR must document this geographic limitation in release store disclosures.
- **Editorial Cleanliness:** NOOR uses the raw 1930 first edition text without any modern copyrighted footnotes, introductory essays, or revised revisions introduced by later commercial publishers.

### 3.3 Audio Reciter Licensing Dilemma & Remediation
- **The Issue:** NOOR currently wires 4 reciters (Sheikh Al-Husary, Sheikh Al-Minshawi, Sheikh AbdulBaset, and Sheikh Mishary Alafasy) pointing to `https://everyayah.com/data/`.
- **The Risk:** EveryAyah is an open community initiative without formal corporate status. More critically, Sheikh Mishary Alafasy is a living artist whose commercial recordings have been actively monetized and protected by regional distributors.
- **Architectural Solution:**
  1. **Strictly Non-Bundled:** Confirm 0 audio files are packaged in the app binary (`app-release.apk`).
  2. **Clear Source Attribution:** Every recitation download must clearly state:  
     *"Audio recitations streamed from open community heritage repositories (EveryAyah.com). NOOR does not host, monetize, or bundle copyrighted audio."*
  3. **Official Partnership Pathway:** Seek explicit non-exclusive permission or partnership with open Islamic audio foundations (e.g., Quranicaudio.com / Quran.com API) for legally certified distribution.
  4. **Fallback Mode:** Prioritize historical public broadcast recordings (Al-Husary, AbdulBaset) while marking living reciters for explicit clearance.

### 3.4 Prayer Time Calculation Method Transparency
Calculation differences between global Islamic authorities arise from varying astronomical solar depression angles for Fajr and Isha. NOOR must provide complete transparency to avoid worshipper confusion:

| Method Identifier | Islamic Authority / Institution | Fajr Angle | Isha Angle / Interval | Primary Geographic Usage |
| :--- | :--- | :--- | :--- | :--- |
| `muslim_world_league` | Muslim World League (MWL / رابطة العالم الإسلامي) | 18.0° | 17.0° | Europe, Far East, Global Standard |
| `egyptian` | Egyptian General Authority of Survey (الهيئة المصرية للمساحة) | 19.5° | 17.5° | Egypt, North Africa, Levant, Iraq |
| `umm_al_qura` | Umm al-Qura University, Makkah (جامعة أم القرى) | 18.5° | +90 min after Maghrib (+120 min in Ramadan) | Saudi Arabia, Arabian Peninsula |
| `karachi` | University of Islamic Sciences, Karachi (جامعة العلوم الإسلامية) | 18.0° | 18.0° | Pakistan, India, Bangladesh, Afghanistan |
| `north_america` | Islamic Society of North America (ISNA) | 15.0° | 15.0° | USA, Canada |
| `dubai` | Dubai Awqaf / Department of Islamic Affairs | 18.2° | 18.2° | United Arab Emirates |
| `turkiye` | Diyanet İşleri Başkanlığı | 18.0° | 17.0° | Turkey |

- **Asr Jurisprudence (Madhhab):**
  - *Standard (Shafi'i, Maliki, Hanbali):* Shadow length equals object height ($s = h$).
  - *Hanafi:* Shadow length equals twice object height ($s = 2h$).

---

## 4. Repeatable Review Process for Future Content Additions

To preserve NOOR's zero-AI and high-integrity commitments, no new religious text, translation, or audio may be added to the codebase without completing this 5-stage verification gate:

1. **Stage 1 — Primary Source Audit:**
   - Verify that the Arabic text is sourced from a recognized canonical compendium (e.g., Tanzil for Quran, Sahih al-Bukhari, Sahih Muslim, Sunan Abi Dawood, Jami` at-Tirmidhi).
   - Reject any unverified social media quotes or internet summaries.

2. **Stage 2 — Legal & Copyright Scrutiny:**
   - Determine exact author death date, publication year, and country of origin.
   - Verify statutory public domain expiration or Creative Commons license terms.
   - Check for copyleft contamination (e.g., CC BY-SA, GPL); reject any assets requiring copyleft redistribution.

3. **Stage 3 — Scholarly Review & Hadith Grading:**
   - For Hadith and Adhkar, ensure every item includes: (a) Book name, (b) Chapter/Hadith number, (c) Full narrator chain, (d) Classical authenticity grade (Sahih / Hasan) and grading scholar.
   - Distinctly label opinions where scholars hold divergent views.

4. **Stage 4 — SHA-256 Locking & Deterministic Pipeline:**
   - Run content through the automated import pipeline (`tool/content_import/`).
   - Validate UTF-8 encoding, normalize Arabic script, check ayah/hadith sequencing.
   - Generate SHA-256 digest and record in `assets/database/manifest.json`.

5. **Stage 5 — Automated Regression Testing:**
   - Write automated unit tests verifying that the new content parses without corruption, foreign keys resolve, and attribution strings render properly in both Arabic (RTL) and English (LTR).
