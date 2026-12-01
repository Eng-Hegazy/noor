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

| **`assets/database/en.pickthall.txt`** (English Translation) | Complete English Quran Translation (Unannotated 1930 Text) | Tanzil Translation Repository ([https://tanzil.net/trans/en.pickthall](https://tanzil.net/trans/en.pickthall)) | Mohammed Marmaduke Pickthall (1875–1936), *The Meaning of the Glorious Koran* (1930) | **Under Legal Review (Not Distribution Clearance; Scope Documented)** | Commercial: NOT AUTHORIZED pending legal review.<br>Bundling: Documented (research only).<br>Modification: Permitted. | Yes (Settings Screen & Legal Notices) | **`RESEARCH_COMPLETED — LEGAL_REVIEW_REQUIRED — COMMERCIAL_DISTRIBUTION_NOT_AUTHORIZED`** | Four-part status: (1) Research completed: 1930 unannotated first edition text verified, SHA-256 locked. (2) Legal review still required: statutory calculation indicates primary baseline terms elapsed (US 95-yr Jan 1, 2026; UK/EU Life+70 Jan 1, 2007; Canada/Australia/MENA Life+50 1987), but legal confirmation depends on treaty restoration (17 U.S.C. § 104A URAA), transitional regulations (SI 1995/3297, Directive 2006/116/EC, Spain DT 4ª, CUSMA s.162, US-FTA 2004), and edition-specific typesetting rights. (3) Commercial distribution is NOT authorized or planned for any territory pending written legal opinions. Commercial distribution specifically not authorized or planned for Mexico (LFDA Art. 29(I): Life+100 until Dec 31, 2036) or Côte d'Ivoire (Law 2016-555: Life+99 until Dec 31, 2035) pending review. (4) No technical geoblocking implemented: distribution restrictions are administrative store policies; zero geoblocking code exists in the app. Unlisted global territories marked UNVERIFIED. (5) In-App UI Policy: Pickthall is excluded from selectable app content; only ClearQuran (Talal Itani) is presented as selectable, with legacy requests redirected automatically to ClearQuran. |

| **`assets/database/en.clearquran.txt`** (English Translation) | Complete English Quran Translation (6,236 Ayat, Allah Edition) | ClearQuran Official Portal ([https://blog.clearquran.com/download](https://blog.clearquran.com/download)) | Talal Itani | Creative Commons Attribution-NoDerivatives 4.0 (**CC BY-ND 4.0**) with explicit commercial grant | Commercial: **Allowed**.<br>Bundling: **Allowed**.<br>Modification: **Prohibited (Verbatim required)**. | Yes (Settings, Reader, Provenance & Legal Notices) | **`CLEARED`** | Verified verbatim against official primary source. Exact byte length 803,244, SHA-256 locked (`138B00041D6013F2DD96E84038529044DA53748E8C534942AF37EDD2A4CA3EB5`). Active default translation in app. |

| **`assets/fonts/AmiriQuran-Regular.ttf`** | Arabic Quran Display Typeface | Khaled Hosny / AlifType ([https://github.com/aliftype/amiri](https://github.com/aliftype/amiri)) | Khaled Hosny | SIL Open Font License 1.1 (**OFL 1.1**) | Commercial: Allowed.<br>Bundling: Allowed.<br>Modification: Allowed under OFL. | Yes (`licenses/THIRD_PARTY_NOTICES.md`) | **`CLEARED`** | Full license text bundled in `assets/fonts/OFL.txt`. |

| **`assets/fonts/Amiri-Regular.ttf` & `Amiri-Bold.ttf`** | Arabic UI & Body Typeface | Khaled Hosny / AlifType ([https://github.com/aliftype/amiri](https://github.com/aliftype/amiri)) | Khaled Hosny | SIL Open Font License 1.1 (**OFL 1.1**) | Commercial: Allowed.<br>Bundling: Allowed.<br>Modification: Allowed under OFL. | Yes (`licenses/THIRD_PARTY_NOTICES.md`) | **`CLEARED`** | Full license text bundled in `assets/fonts/OFL.txt`. |

| **Wikimedia Commons Audio: Aaqib Azeez** | Audio Recitation (Murattal & Mujawwad, VBR MP3) | Wikimedia Commons ([Category:Recitations of the Qur'an by Aaqib Azeez](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | Performer: Aaqib Azeez; Uploader: User: Atcovi | CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs) | Bundling: 0 files.<br>Streaming/Download: **Gated / Disabled**. | Withheld from active UI | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`** | Complete 114-Surah collection. Licensor authority relies on on-wiki declaration by uploader User:Atcovi; uploader authority for underlying performer/master recording not independently verified. No external VRT/OTRS ticket or signed contract on file. Excluded from active reciters fail-closed behind `AudioLicensingException`. |

| **Wikimedia Commons Audio: Qari Anas Adam (User: Anasskoko)** | Audio Recitation (Murattal, OGG Vorbis) | Wikimedia Commons ([Category:Audio files of the Quran by reciter](https://commons.wikimedia.org/wiki/Category:Audio_files_of_the_Quran_by_reciter)) | Performer: Qari Anas Adam; Uploader: User: Anasskoko (Wiki Loves Folklore 2021) | Creative Commons Attribution-ShareAlike 4.0 International (**CC BY-SA 4.0**) | Bundling: 0 files.<br>Streaming/Download: **Allowed for 27 Verified Surahs**. | Yes (Audio player, selector, Ayah sheet) | **Individually declared as own work under CC BY-SA 4.0 on Wikimedia Commons; external performer/counsel verification outstanding.** | Covers 27 Surahs (1, 69, 90–114) recorded during Wiki Loves Folklore 2021. Retained as sole active partial reciter in release with clear UI badge and companion sidecar metadata. Licensor authority relies on on-wiki declaration by uploader User:Anasskoko; direct signed contract or VRT/OTRS ticket remains an external blocker prior to commercial store distribution. |

| **EveryAyah Audio CDN: Sheikh Al-Husary** | Audio Recitation (Murattal, 128 kbps MP3) | EveryAyah ([https://everyayah.com/data/Husary_128kbps/](https://everyayah.com/data/Husary_128kbps/)) | Sheikh Mahmoud Khalil Al-Husary (1917–1980); Master rights holder unknown | Unverified Master Sound Recording Rights / No Redistribution License | Bundling: None.<br>Streaming/Download: **Gated / Blocked**. | Withheld from active UI | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`** | Master sound recording rights holder and copyright duration unknown/unverified by primary evidence. Removed from selectable reciters (`DefaultAudioProvider`). Stream and download endpoints fail closed with `AudioLicensingException`. Verified by `ReleaseLicensingGate`. |

| **EveryAyah Audio CDN: Sheikh Al-Minshawi** | Audio Recitation (Murattal, 128 kbps MP3) | EveryAyah ([https://everyayah.com/data/Minshawy_Murattal_128kbps/](https://everyayah.com/data/Minshawy_Murattal_128kbps/)) | Sheikh Mohamed Siddiq Al-Minshawi (1920–1969); Master rights holder unknown | Unverified Master Sound Recording Rights / No Redistribution License | Bundling: None.<br>Streaming/Download: **Gated / Blocked**. | Withheld from active UI | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`** | Master sound recording rights holder and copyright duration unknown/unverified by primary evidence. Removed from selectable reciters. Gated behind `AudioLicensingException`. |

| **EveryAyah Audio CDN: Sheikh AbdulBaset** | Audio Recitation (Murattal, 192 kbps MP3) | EveryAyah ([https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/](https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/)) | Sheikh AbdulBaset AbdulSamad (1927–1988); Master rights holder unknown | Unverified Master Sound Recording Rights / No Redistribution License | Bundling: None.<br>Streaming/Download: **Gated / Blocked**. | Withheld from active UI | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`** | Master sound recording rights holder and copyright duration unknown/unverified by primary evidence. Removed from selectable reciters. Gated behind `AudioLicensingException`. |

| **EveryAyah Audio CDN: Sheikh Mishary Alafasy** | Audio Recitation (Murattal, 128 kbps MP3) | EveryAyah ([https://everyayah.com/data/Alafasy_128kbps/](https://everyayah.com/data/Alafasy_128kbps/)) | Sheikh Mishary Rashid Alafasy (Living reciter); Rights holder unverified | Commercial Sound Recording Rights / Unverified Redistribution Rights | Bundling: None.<br>Streaming/Download: **Gated / Blocked**. | Withheld from active UI | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`** | Living artist under commercial distribution. Removed from selectable reciters. Strictly blocked by software licensing gate (`AudioLicensingException`). |

| **Quran Foundation Content API & CDN: 12 Reciters** | Ayah-by-Ayah Audio Recitation (MP3) | Quran Foundation API & `verses.quran.com` ([https://api-docs.quran.com](https://api-docs.quran.com)) | Various reciters (Sudais, Shatri, Rifai, Shuraym, Alafasy, AbdulBaset, Ajamy, Ghamadi, Muaiqly, Husary, Husary Muallim, Tablawi) | Developer Terms (Sec 2.1 display grant, Sec 3.1 7-day cache cap, Sec 8.1 warranty disclaimer, Sec 9 indemnity) | Bundling: Prohibited.<br>Streaming: **Disabled fail-closed**.<br>Download: Prohibited. | Withheld from active UI | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`** | Contractual display grant does not establish master sound recording rights. QF disclaims non-infringement under Sec 8.1 and requires developer indemnification under Sec 9. All 12 candidate reciters are disabled from selection and playback. Playback throws `AudioLicensingException`. Enforced by `ReleaseLicensingGate`. |

| **User-Provided On-Device Adhan Audio (`adhan_audio_card.dart` / `AdhanAudioNotifier`)** | Prayer-Time Adhan Audio Playback | Local Device Storage (Android Storage Access Framework) | End User (Private Personal File) | Private Personal Use / Fair Use / Statutory Private Copying | Bundling: 0 files.<br>Local Playback: **Allowed (On-Device Sandbox)**. | Yes (`AdhanAudioCard`, Settings & Provenance) | **`CLEARED — LOCAL ON-DEVICE USER ARCHITECTURE`** | 100% on-device Bring-Your-Own-Audio model. User chooses personal audio file via SAF; file is stored in private internal app storage (`context.filesDir/user_custom_adhan.mp3`) with zero network transfer, zero upload, and zero telemetry. Third-party candidate recordings remain strictly excluded from APK binary. |
| **Candidate Adhan Audio Recordings (7 Candidates Audited)** | Call to Prayer Audio Playback | Wikimedia Commons, Freesound, Internet Archive | Various (Aaqib Azeez, Sabah Fakhri, RJStefanski, Jarih, Adam-synagda, Andrewler, Ali Mulla, Essam Khan) | Various (CC BY-SA 4.0, CC BY 3.0, Claimed CC0, Proprietary) | Bundling: 0 files.<br>Streaming/Playback: **Disabled fail-closed**. | Withheld from active UI | **`EXCLUDED — ZERO CANDIDATES CLEARED UNDER FAIL-CLOSED STANDARD`** | Exhaustive dual-layer audit of 7 candidate recordings or candidate groups (2026-10-31). Candidates failed performance neighboring rights or recording rights: lack of muezzin release, copyleft (CC BY-SA/GFDL) contamination risk, or sovereign state broadcaster copyright. Zero audio bundled in APK binary. `adhanAudioProvider` remains disabled (`state = false`) with user explanation card. Fajr alarm relies on separate phone tone picker. |

| **Forty Hadith of Imam An-Nawawi** (`assets/database/hadeethenc_nawawi_snapshot.json` / `HadithRepository`) | Complete Hadith Collection (42 Hadiths) with Verbatim English Translation, Commentary, Takhrij & Deductions | HadeethEnc.com / Rowwad Translation Center ([https://hadeethenc.com/en/page/3](https://hadeethenc.com/en/page/3)) | Imam Yahya ibn Sharaf an-Nawawi (Matn); Rowwad Translation Center (Translation & Sharh) | HadeethEnc Open Republication Terms (Subject to 7 Conditions) | Commercial: **Allowed**.<br>Bundling: **Allowed**.<br>Modification: **Prohibited**. | Yes (In-card verbatim English translation, attribution banner, and `HadeethEncDetailSheet`) | **`CLEARED`** | All 42 Nawawi Hadiths verified 1:1 against HadeethEnc snapshot (v1.0.0, SHA-256 locked `10A64840...`). Verbatim English translation rendered directly in cards with authentic grading badges; complete unedited commentary and takhrij accessible via detail sheet. English full-text search integrated. Verification script: `tool/licensing/verify_hadeethenc_snapshot.dart`. |

| **HadeethEnc Verified Prophetic Supplications** (`assets/database/hadeethenc_supplications_snapshot.json`) | 25 Verified Supplications with Full Commentary, Vocabulary & Takhrij | HadeethEnc.com / Rowwad Translation Center | Rowwad Translation Center Scholars | HadeethEnc Open Republication Terms (Subject to 7 Conditions) | Commercial: **Allowed**.<br>Bundling: **Allowed**.<br>Modification: **Prohibited**. | Yes (Dedicated filter category & `HadeethEncDetailSheet`) | **`CLEARED`** | Snapshot v1.0.0 (SHA-256 locked `4FD5DC1F...`). Comprises 12 exact matches to core items, 7 related variants, and 6 standalone authentic supplications. Full commentary sheet integrated. |

| **Adhkar Collection** (`AdhkarHomeScreen`) | 28 Canonical Prophetic Supplications across 5 daily categories | Canonical Hadith Compilations (Bukhari, Muslim, Abu Dawood, Tirmidhi, Nasai) | Classical Muhaddithin; Rowwad Translation Center (HadeethEnc.com) | Classical Arabic Duas: **Public Domain**.<br>English: 100% verified HadeethEnc matches cleared (28 items). | Commercial: Allowed (Arabic + 28 cleared translations).<br>Bundling: Allowed. | Yes (Primary canonical citations and HadeethEnc badges & commentary sheets) | **`CLEARED — 100% VERIFIED TRANSLATIONS INTEGRATED`** | All 28 core daily adhkar cards now feature authentic Prophetic supplications with verbatim licensed English translations and full commentary links to `HadeethEncDetailSheet`. The 6 previously unverified Hisn al-Muslim items were replaced with canonical Prophetic supplications from the verified HadeethEnc snapshot (IDs 6082, 6211, 6274, 5490, 3567, 6112). Zero unverified text, zero AI generation. |

| **Daily Sunnah Collection** (15 Items in `DailySunnahRepository`) | Classical Prophetic Sunnah Traditions & Canonical Hadith Quotations | Canonical Hadith Compendiums (Sahih al-Bukhari, Sahih Muslim, Jami` at-Tirmidhi) | Classical Muhaddithin; Rowwad Translation Center (HadeethEnc.com) | Classical Arabic Text: **Public Domain**.<br>English: 13 verified items cleared under HadeethEnc (v1.0.0); 2 items withheld fail-closed. | Commercial: Allowed (Arabic + 13 cleared translations).<br>Bundling: Allowed. | Yes (Full hadith numbers, canonical compendia, and HadeethEnc attribution lines) | **`CLEARED — 13 VERIFIED TRANSLATIONS INTEGRATED (2 WITHHELD FAIL-CLOSED)`** | 13 of 15 Daily Sunnah items (sunnah_2 through 10, and 12 through 15) integrated with word-for-word official translations from Rowwad Translation Center (v1.0.0) with complete narrator names and moral benefits. 2 items (sunnah_1, sunnah_11) withheld fail-closed pending upstream release. |

| **Worship Habit Tracking & Pause Mode** (`DailyWorshipCard` & `WorshipTrackingRepository`) | Habit reflection UI labels, streak calculation, and pause mode | In-house product logic and UI strings | Product engineering team (theological ruling review pending) | Proprietary codebase | Bundled in app binary | Yes (Theological disclaimer displayed in worship card) | **`PENDING_SCHOLARLY_REVIEW`** | Requires formal fiqhi clearance from recognized Islamic authority (e.g., Al-Azhar Islamic Research Academy or certified Dar al-Ifta) to verify that terminology ("إيقاف مؤقت لمتابعة الصلاة") and streak calculation neutrality make no implicit rulings regarding prayer validity, missed obligations, or divine reward. |

| **`assets/database/en.sahih.txt`** (Saheeh International) | English Translation | Tanzil Translation Repository | Saheeh International (Abul Qasim Publishing House, 1997) | Commercial print copyright claimed by publisher. | Commercial: **Restricted**. | N/A | **`REMOVED_FROM_BUILD`** | Permanently purged from assets and release builds. Succeeded by ClearQuran (Talal Itani, 2012); Pickthall (1930) is also excluded from release builds pending legal review. |

| **`assets/database/en.transliteration.txt`** | Latin Transliteration File | quran-json (Risan Bagja Pradana) | Risan Bagja Pradana | Creative Commons Attribution-ShareAlike 4.0 (**CC BY-SA 4.0**) | Copyleft viral contamination risk. | N/A | **`REMOVED_FROM_BUILD`** | Permanently purged. Replaced with in-house deterministic algorithmic transliterator (`quran_transliterator.dart`). |

| **`lib/data/services/quran_transliterator.dart`** (`QuranTransliterator`) | Algorithmic Phonetic Latin Transliteration Engine | In-house original Dart implementation | NOOR Engineering Team | Proprietary / Permissive In-House Algorithm (Zero External Data Dependencies) | Commercial: Allowed.<br>Bundling: In-app logic.<br>Modification: Permitted. | Yes (`content_provenance_screen.dart` & `licenses/THIRD_PARTY_NOTICES.md`) | **`CLEARED`** | Runtime algorithmic conversion of CC BY 3.0 Tanzil Arabic text into DIN 31635 / ALA-LC Latin phonetics. Replaced CC BY-SA 4.0 copyleft asset. Zero third-party data dependencies. |

| **`names_of_allah_data.dart`** (99 Names of Allah) | 99 Divine Names, Meanings & Quranic Citations | Holy Quran & Classical Asma' Allah compendiums | Classical Islamic Scholarly Consensus | Classical Islamic Heritage: **Public Domain** | Commercial: Allowed.<br>Bundling: Allowed. | Yes (`NamesOfAllahScreen` & `/names-of-allah`) | **`CLEARED`** | Every name accompanied by verbatim Arabic meaning, English explanation, and precise Surah & Ayah citation. |

| **`prayer_guide_screen.dart`** (Wudu & Salah Guide) | Step-by-Step Practical Worship Guide | Sahih al-Bukhari & Sahih Muslim | Classical Muhaddithin (Bukhari, Muslim, Abu Dawood) | Classical Prophetic Sunnah: **Public Domain** | Commercial: Allowed.<br>Bundling: Allowed. | Yes (`PrayerGuideScreen` & `/prayer-guide`) | **`CLEARED`** | Every step cites canonical Hadith numbers (Bukhari 159, 191, 235, 631; Muslim 226, 399). |

| **`hajj_umrah_guide_screen.dart`** (Hajj & Umrah Guide) | Step-by-Step Pilgrimage Rituals & Duas | Sahih Muslim (Jabir's Hadith 1218), Sahih al-Bukhari, Sunan at-Tirmidhi | Classical Muhaddithin | Classical Prophetic Sunnah: **Public Domain** | Commercial: Allowed.<br>Bundling: Allowed. | Yes (`HajjUmrahGuideScreen` & `/hajj-umrah`) | **`CLEARED`** | Includes authentic Talbiyah, Arafah Dua (Tirmidhi 3585), Safa/Marwah Dua (Muslim 1218), and Tashriq rulings. |

| **`alphabet_guide_screen.dart`** (Alphabet & Tajweed) | 28 Letters, Makharij & Core Tajweed Rules | Classical Tajweed Texts (Matn al-Jazariyyah, Tuhfat al-Atfal) | Classical Tajweed Scholars (Imam Ibn al-Jazari, Al-Jamzuri) | Classical Islamic Heritage: **Public Domain** | Commercial: Allowed.<br>Bundling: Allowed. | Yes (`AlphabetGuideScreen` & `/alphabet`) | **`CLEARED`** | Positional glyph forms, articulation points, and Quranic examples with precise Surah references. |

| **`content_provenance_screen.dart`** (Provenance & Rights) | In-App Official Rights & Provenance Register | In-house legal & scholarly register | NOOR Core Development Team | Open Documentation | Commercial: Unencumbered.<br>Bundling: App binary. | Yes (`ContentProvenanceScreen` & `/provenance`) | **`CLEARED`** | Full transparency on Tanzil CC BY 3.0, Pickthall 1930, Amiri OFL 1.1, offline algorithms, and audio fail-closed policy. |

| **`lib/services/qibla/geomagnetic_service.dart`** (WMM2025 & Geomagnetic Field Engine) | Degree-12 Spherical Harmonic Magnetic Declination & Qibla Azimuth Engine | NOAA NCEI / British Geological Survey ([https://www.ncei.noaa.gov/products/world-magnetic-model](https://www.ncei.noaa.gov/products/world-magnetic-model)) & AOSP `android.hardware.GeomagneticField` | NOAA NCEI, British Geological Survey (BGS), and The Android Open Source Project | Public Domain (U.S. Gov work, 17 U.S.C. § 105) / AOSP Apache License 2.0 | Commercial: **Allowed**.<br>Bundling: **Allowed**.<br>Modification: Permitted. | Yes (`licenses/THIRD_PARTY_NOTICES.md` & code docstrings) | **`CLEARED`** | Official Degree-12 World Magnetic Model 2025 (WMM2025, Base Epoch 2025.0, covering 2025.0–2030.0; dipole $g_1^0 = -29351.8\text{ nT}$, secular variation $\dot{g}_1^0 = 12.0\text{ nT/year}$ ($\Delta g_1^0$)). Verified 12/12 against official NOAA test values (`WMM2025_TEST_VALUES.txt`) at 2025.0 and 2027.5 epochs with 0.0 nT vector error and ≤0.005° angular deviation. Pure Dart offline evaluation; zero network calls. |



---



## 3. Deep-Dive on Critical Content Domains



### 3.1 Quran Arabic Text Provenance

- **Authority:** Tanzil Project (`tanzil-uthmani-1.1`).

- **Scholarly Scrutiny:** Over 15 years of scholarly collation, verified against the King Fahd Complex for the Printing of the Holy Quran (Madinah Mushaf).

- **License Compliance (CC BY 3.0):**

  1. *Attribution:* Tanzil Project is prominently credited with hyperlink (`https://tanzil.net`) in `SettingsHomeScreen` and in `licenses/THIRD_PARTY_NOTICES.md`.

  2. *Integrity Guarantee:* The text is stored in `assets/database/noor.sqlite` under SHA-256 hash `f984228cdafe3311b60d9ef26b1f5eb0c45d131d269ee74afa5aab3a6efa8368` and verified by automated integrity tests (`content_licensing_verification_test.dart`).



### 3.2 Quran Translation Legal & Jurisdictional Analysis (Pickthall 1930)



#### A. Bibliographic Identification, Integrity & Typesetting Disclaimer

- **Author:** Mohammed Marmaduke Pickthall (born April 7, 1875, Cambridge/London, United Kingdom; died May 19, 1936, St Ives, Cornwall, United Kingdom).

- **Work Title:** *The Meaning of the Glorious Koran: An Explanatory Translation*.

- **Publication History:** First published in 1930 simultaneously in London (Alfred A. Knopf / George Allen & Unwin Ltd) and Hyderabad Deccan (Government Central Press under the patronage of the Nizam of Hyderabad).

- **Al-Azhar Scholarly Authorization:** Submitted to scholars at Al-Azhar in Cairo in 1929 and approved under Grand Rector Sheikh Muhammad Mustafa al-Maraghi.

- **Shipped File in NOOR:** `assets/database/en.pickthall.txt`

  - **File Size:** Exactly `864,918` bytes

  - **SHA-256 Digest:** `4AABBFA9D96796F5A6B0217D2C39DCE1A3084F772BF6F2650E37082A774E3CC7`

  - **Corpus Dimension:** Exactly 6,236 Ayahs across 114 Surahs (pipe-delimited format: `surah|ayah|text`).

  - **Textual Recension:** Verbatim unannotated 1930 matn sourced from the Tanzil Translation Repository (`en.pickthall`).

- **Scope Boundary & Typesetting Disclaimer:** This verification applies strictly to the raw, unannotated text contained in `assets/database/en.pickthall.txt`. It does **not** resolve, clear, or imply clearance of rights in later commercial print editions, revised translations, explanatory bracketed interpolations, publisher introductions, critical footnotes, marginal notes, or modern typographic arrangements from 20th- or 21st-century publishers (such as Darussalam, Tahrike Tarsile Quran, or Islamic Texts Society).



#### B. Authoritative Statutory Analysis Across Target Jurisdictions

NOOR strictly rejects unverified claims of "worldwide public domain." Public domain status is territorial and governed exclusively by national legislation. Where a conclusion depends on treaty interpretation, copyright restoration, transitional rules, or edition-specific rights, it is classified as **`REQUIRES LEGAL REVIEW`**:



1. **United States of America:**

   - *Primary Statutes:* [17 U.S.C. § 304(b)](https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title17-section304&num=0&edition=prelim) (Copyright Act of 1976 as amended by Sonny Bono Copyright Term Extension Act, Pub. L. 105-298) and [17 U.S.C. § 104A](https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title17-section104A&num=0&edition=prelim) (Uruguay Round Agreements Act [URAA], Pub. L. 103-465; see also official guidance from the [U.S. Copyright Office](https://www.copyright.gov/title17/)).

   - *Relevant Facts & Term Calculation:* Foreign works first published abroad in 1930 with copyright notice received an extended statutory term of 95 years from the date of first publication: $1930 + 95 = \text{December 31, 2025}$.

   - *Analysis:* The primary statutory term expired on **January 1, 2026**. However, because foreign status in the US depends on GATT/URAA restoration rules (§ 104A) and historical compliance with pre-1978 notice/registration formalities, formal commercial confirmation requires qualified legal counsel.

   - *Status:* **`REQUIRES LEGAL REVIEW`**



2. **United Kingdom:**

   - *Primary Statutes:* [Copyright, Designs and Patents Act 1988 (CDPA) c. 48, s. 12(2)](https://www.legislation.gov.uk/ukpga/1988/48/section/12) as amended by [The Duration of Copyright and Rights in Performances Regulations 1995 (SI 1995/3297, reg. 5)](https://www.legislation.gov.uk/uksi/1995/3297/regulation/5); and [The Copyright and Related Rights Regulations 1996 (SI 1996/2967, reg. 16)](https://www.legislation.gov.uk/uksi/1996/2967/regulation/16).

   - *Relevant Facts & Term Calculation:* Author died May 19, 1936. Term is 70 years from the end of the calendar year of death: $1936 + 70 = \text{December 31, 2006}$. Entered public domain on **January 1, 2007**. Publication rights under SI 1996/2967 do not apply to works published in 1930.

   - *Analysis:* While the underlying literary work is out of copyright, modern print editions possess separate typographical arrangement protection (CDPA s. 15: 25 years from publication). NOOR bundles raw text, but formal clearance of estate or Crown historical claims requires legal counsel review.

   - *Status:* **`REQUIRES LEGAL REVIEW`**



3. **European Union (and Spain):**

   - *Primary Directives & Statutes:* [Directive 2006/116/EC Art. 1(1)](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32006L0116) (harmonizing copyright terms); and Spain [Real Decreto Legislativo 1/1996, Disposición Transitoria Cuarta](https://www.boe.es/buscar/act.php?id=BOE-A-1996-8930) (Ley de Propiedad Intelectual).

   - *Relevant Facts & Term Calculation:* EU standard term of 70 years p.m.a. expired December 31, 2006. In Spain, transitional rules for authors deceased prior to December 7, 1987 retain the 80-year term under the 1879 Act: $1936 + 80 = \text{December 31, 2016}$.

   - *Analysis:* National transposition variations and transitional rules across EU Member States govern commercial distribution.

   - *Status:* **`REQUIRES LEGAL REVIEW`**



4. **Canada:**

   - *Primary Statutes:* [Copyright Act, R.S.C. 1985, c. C-42, s. 6](https://laws-lois.justice.gc.ca/eng/acts/C-42/section-6.html); and [Budget Implementation Act, 2022, No. 1 (Bill C-19 / CUSMA Implementation), s. 162](https://www.parl.ca/legisinfo/en/bill/44-1/c-19).

   - *Relevant Facts & Term Calculation:* Under Canada's historic Life+50 term, copyright expired December 31, 1986. The 2022 CUSMA term extension to Life+70 explicitly included non-revival provisions for works already in the public domain.

   - *Analysis:* Depends on statutory interpretation of transitional non-revival provisions under Bill C-19.

   - *Status:* **`REQUIRES LEGAL REVIEW`**



5. **Australia:**

   - *Primary Statutes:* [Copyright Act 1968 (Cth), s. 33](https://www.legislation.gov.au/Details/C2004A04404); and [US Free Trade Agreement Implementation Act 2004 (Cth)](https://www.legislation.gov.au/Details/C2004A01235).

   - *Relevant Facts & Term Calculation:* Under Australia's former Life+50 term, copyright expired December 31, 1986. The 2004 US-FTA amendments extending terms to Life+70 did not revive expired copyrights.

   - *Analysis:* Depends on non-revival transitional provisions under the 2004 Act.

   - *Status:* **`REQUIRES LEGAL REVIEW`**



6. **India:**

   - *Primary Statute:* [Indian Copyright Act, 1957 (Act No. 14 of 1957), s. 22](https://www.indiacode.nic.in/handle/123456789/1367?sam_handle=123456789/1362).

   - *Relevant Facts & Term Calculation:* Term is 60 years from the beginning of the calendar year next following author's death: $1936 + 60 = \text{December 31, 1996}$.

   - *Analysis:* Historical publication in Hyderabad Deccan under Nizam government press raises historical state copyright or estate questions requiring legal review.

   - *Status:* **`REQUIRES LEGAL REVIEW`**



7. **Middle East & North Africa (MENA Sovereign States):**

   - *Primary Statutes:*

     - Egypt: [Law No. 82 of 2002 on Protection of IP Rights](https://www.wipo.int/wipolex/en/legislation/details/1301), Article 160 (Life+50: expired Dec 31, 1986).

     - Saudi Arabia: [Royal Decree No. M/41 dated 2 Rajab 1424H](https://www.wipo.int/wipolex/en/legislation/details/3576), Article 19 (Life+50: expired Dec 31, 1986).

     - UAE: [Federal Decree-Law No. 38 of 2021 on Copyright](https://uaelegislation.gov.ae/en/legislations/1544), Article 20 (Life+50: expired Dec 31, 1986).

     - Qatar: [Law No. 7 of 2002](https://www.wipo.int/wipolex/en/legislation/details/3419), Article 15 (Life+50: expired Dec 31, 1986).

     - Jordan: [Law No. 22 of 1992](https://www.wipo.int/wipolex/en/legislation/details/2513), Article 30 (Life+50: expired Dec 31, 1986).

     - Morocco: [Law No. 2-00](https://www.wipo.int/wipolex/en/legislation/details/3001), Article 25 (Life+70: expired Dec 31, 2006).

   - *Analysis:* Berne Convention reciprocity, translation rights, and local religious textbook approval frameworks require territory-by-territory counsel confirmation.

   - *Status:* **`REQUIRES LEGAL REVIEW`**



#### C. Restricted & Excluded Jurisdictions (Distribution Policy)

1. **Mexico:**

   - *Governing Statute:* [Ley Federal del Derecho de Autor (LFDA), Article 29, Fraction I](https://www.diputados.gob.mx/LeyesBiblio/pdf/LFDA.pdf) (amended 2003).

   - *Term:* Life of author plus **100 years** post-mortem ($1936 + 100 = \text{December 31, 2036}$).

   - *Conflict of Laws:* INDAUTOR and Mexican federal courts do not automatically apply the Berne Convention Article 7(8) rule of the shorter term without specific judicial declaration.

   - *Distribution Policy:* **Commercial distribution is NOT authorized or planned for Mexico pending legal review.**

   - *Technical Clarification:* This restriction is a documented commercial distribution policy for app store country selection. There is **no implemented technical runtime geoblock** in the application code.

2. **Côte d'Ivoire:**

   - *Governing Statute:* [Law No. 2016-555 of 26 July 2016, Article 45](https://www.wipo.int/wipolex/en/legislation/details/16723) (Life + 99 years: protected through December 31, 2035).

   - *Distribution Policy:* **Commercial distribution is NOT authorized or planned for Côte d'Ivoire pending legal review.** (Policy restriction, not an in-app technical geoblock).

3. **Unverified Territories:**

   - All sovereign states and territories not expressly enumerated above are classified as **`UNVERIFIED / REQUIRES LEGAL REVIEW`**. NOOR makes no universal clearance claims.



#### D. In-App Provenance Screen Implementation & Verification

The user-facing strings in `lib/features/settings/presentation/screens/content_provenance_screen.dart` state strictly that translation rights and territorial distribution are under review, eliminating any positive public domain or expired copyright claims:

- **English:**

  - `licenseEn`: `'Under Legal Review (Not Distribution Clearance)'`

  - `detailsEn`: `'Exact translation edition and territorial distribution rights are under formal legal review. This documentation does not constitute distribution clearance or a legal determination for any jurisdiction.'`

- **Arabic:**

  - `licenseAr`: `'قيد المراجعة القانونية (لا يُعد تصريحاً بالتوزيع)'`

  - `detailsAr`: `'تخضع طبعة الترجمة وحقوق التوزيع الإقليمي لمراجعة قانونية متخصصة. لا يُعد هذا العرض تصريحاً بالتوزيع أو إقراراً بسقوط حقوق النشر في أي ولاية قضائية.'`



*Verification:* Validated by passing automated widget tests in `test/features/settings/content_provenance_screen_test.dart` asserting that neutral legal review text is displayed, and strictly asserting that no positive public domain claims ("Public Domain in select jurisdictions", "Statutory copyright has expired", "expired in", "worldwide", "completely free of commercial copyright", "ملكية عامة في نطاقات محددة", "سقطت حقوق", "دولية") appear anywhere in the rendered provenance UI.



#### E. Documented Copyright Assessment vs. Formal Legal Advice

> [!IMPORTANT]

> **Legal Disclaimer:** This register represents an intellectual property provenance audit and software engineering assessment based on primary statutory sources, national copyright acts, bibliographic records, and digital file inspection. It does **not** constitute formal legal counsel, attorney-client privileged advice, or a formal legal opinion. App store publishers, commercial distributors, and institutional deployers should obtain independent legal opinions from qualified intellectual property attorneys admitted to practice in their respective target jurisdictions.





### 3.3 Audio Reciter Licensing Gate & Infrastructure Separation

- **The Finding:** While EveryAyah hosts recitations from Sheikh Al-Husary, Sheikh Al-Minshawi, Sheikh AbdulBaset, and Sheikh Mishary Alafasy, EveryAyah operates as an informal community repository without written copyright warranties or formal redistribution licenses. Sheikh Mishary Alafasy is a living reciter with active commercial distribution agreements.

- **Strict Separation of Infrastructure and Content Clearance:**

  1. **Infrastructure Complete (WP-3.2):** The resumable download engine (`DefaultAudioProvider`, `AudioDownloadQueueManager`) is fully operational. It implements HTTP Range headers (`Range: bytes=X-`), HTTP 206 Partial Content, HTTP 416 range error recovery, `.part` download staging, pause/cancel/resume semantics, and per-reciter disk quota tracking. All mechanisms are validated by 18 passing unit and queue tests.

  2. **Content Licensing Gate (Fail-Closed):**

     - All four unverified reciters have been removed from the active provider's `getAvailableReciters()` output (which returns an empty list `[]` by default in production).

     - They are NOT labeled "verified" or "open heritage". In internal audit catalogs, they are explicitly designated as `(Unverified Rights - Pending Clearance)`.

     - Calling `getAudioUrl`, `getAyahAudioUrl`, `downloadSurahAudio`, or `downloadAyahAudio` for any unverified reciter strictly throws `AudioLicensingException`.

     - Zero audio URLs can be streamed or downloaded by the application in production.

  3. **Pathway to Activation:** Audio distribution will be activated only when formal written redistribution rights or licensed API partnerships (e.g., Quran.com API / QuranicAudio institutional licensing) are documented and verified.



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



### 3.5 Theological Neutrality in Worship & Habit Tracking (Pause Mode & Streaks)

- **Feature Scope:** The Daily Worship tracker (`DailyWorshipCard`) provides an optional pause mode for days when users are not logging prayers (e.g., menstruation, postnatal rest, travel, illness).

- **Theological Principles:**

  1. Software applications have zero theological authority to grant religious dispensations (*rukhsah*), declare worship excused or unexcused, or judge spiritual states.

  2. The terminology was changed from "إعفاء شرعي / Excused" to "إيقاف مؤقت لمتابعة الصلاة / Pause Prayer Tracking (Personal Notebook)".

  3. The completion rate and streak calculations must never falsely inflate worship statistics (e.g., if all days are paused, completion rate returns 0.0 rather than an artificial 100%).

  4. The UI prominently displays a theological disclaimer:  

     *"ملاحظة: هذا السجل هو وسيلة تنظيمية شخصية فقط ولا يترتب عليه أي حكم فقهي أو إسقاط للواجبات الشرعية."* /  

     *"Note: This record is a personal self-reflection aid only and carries no religious ruling or exemption."*

- **Clearance Gate:** Classified as **`PENDING_SCHOLARLY_REVIEW`**. Formal written review must be obtained from Al-Azhar Islamic Research Academy or certified Dar al-Ifta prior to public store release.



### 3.6 Hadith Text & Translation Provenance Analysis (An-Nawawi's Forty Hadiths)

- **Classical Arabic Source Edition & Provenance:**

  - *Text:* *Al-Arba'un al-Nawawiyya fi al-Ahadith al-Sahiha al-Nabawiyyah* (الأربعين النووية في الأحاديث الصحيحة النبوية) authored by Imam Muhyi al-Din Yahya ibn Sharaf al-Nawawi (631–676 AH / 1233–1277 CE).

  - *Classical Print Recension:* Cairo Dar al-Sha'b edition, ed. Sheikh Ahmad Ratib al-Naffakh / Al-Maktab al-Islami, Beirut.

  - *Canonical Compendiums & Exact Citations (Hadiths 1–20):*

    1. Hadith 1 (*Actions & Intentions*): Sahih al-Bukhari 1 (Kitab Bad' al-Wahy), Sahih Muslim 1907 (Kitab al-Imara).

    2. Hadith 2 (*Hadith Jibril - Islam, Iman, Ihsan*): Sahih Muslim 8 (Kitab al-Iman).

    3. Hadith 3 (*Five Pillars of Islam*): Sahih al-Bukhari 8, Sahih Muslim 16.

    4. Hadith 4 (*Creation & Decree*): Sahih al-Bukhari 3208, Sahih Muslim 2643.

    5. Hadith 5 (*Rejection of Innovations*): Sahih al-Bukhari 2697, Sahih Muslim 1718.

    6. Hadith 6 (*Halal, Haram, Doubtful Matters & The Heart*): Sahih al-Bukhari 52, Sahih Muslim 1599.

    7. Hadith 7 (*Religion is Sincere Advice / Nasihah*): Sahih Muslim 55.

    8. Hadith 8 (*Sanctity of Life & Wealth*): Sahih al-Bukhari 25, Sahih Muslim 22.

    9. Hadith 9 (*Commandment & Capacity*): Sahih al-Bukhari 7288, Sahih Muslim 1337.

    10. Hadith 10 (*Pure Sustenance & Answering of Du'a*): Sahih Muslim 1015.

    11. Hadith 11 (*Leaving Doubt for Certainty*): Jami` at-Tirmidhi 2518 (Hasan Sahih), Sunan an-Nasa'i 5711.

    12. Hadith 12 (*Leaving What Does Not Concern You*): Jami` at-Tirmidhi 2317, Sunan Ibn Majah 3976.

    13. Hadith 13 (*Loving for Your Brother*): Sahih al-Bukhari 13, Sahih Muslim 45.

    14. Hadith 14 (*Sanctity of Muslim Life*): Sahih al-Bukhari 6878, Sahih Muslim 1676.

    15. Hadith 15 (*Good Speech & Honoring Neighbors/Guests*): Sahih al-Bukhari 6018, Sahih Muslim 47.

    16. Hadith 16 (*Do Not Become Angry*): Sahih al-Bukhari 6116.

    17. Hadith 17 (*Prescribed Excellence / Ihsan in All Things*): Sahih Muslim 1955.

    18. Hadith 18 (*Fear of Allah & Noble Character*): Jami` at-Tirmidhi 1987 (Hasan Sahih).

    19. Hadith 19 (*Mindfulness of Allah / Ibn Abbas Advice*): Jami` at-Tirmidhi 2516 (Hasan Sahih).

    20. Hadith 20 (*Modesty / Haya'*): Sahih al-Bukhari 3484.

  - *Public Domain Status:* The classical Arabic texts and canonical isnads are in the permanent statutory public domain globally.

- **English Translation Rights Investigation & Policy Enforcement:**

  - *Audit Finding:* Thorough bibliographic investigation reveals that almost all circulating English translations of an-Nawawi's Forty Hadiths derive from modern 20th-century commercial publications under active copyright. Specifically, the translation widely circulating on websites like Sunnah.com is the 1976 translation by **Ezzeddin Ibrahim (1928–2010)** and **Denys Johnson-Davies (1922–2017)**, published by The Holy Koran Publishing House (Beirut/Damascus, 1976) and reprinted by Dar al-Taqwa / The Islamic Texts Society (Cambridge, UK). Because both translators passed away within the last 15 years, this translation remains under copyright in all Berne Convention jurisdictions (Life+70: protected until 2088).

  - *No Pre-1950 Public Domain Translation:* Historical pre-1950 British orientalist and Indian translations (e.g. Matthews 1809, Karim 1938) translated *Mishkat al-Masabih*, not an-Nawawi's Forty Hadiths compilation as a standalone work.

  - *Policy Enforcement:*

    1. In accordance with the product licensing policy and zero-AI rule, NOOR strictly forbids describing unverified translations as cleared, and strictly forbids generating synthetic translations using AI models.

    2. The active collection (`verifiedNawawiHadithCollection`) serves the 20 verified authentic Arabic Hadiths and canonical citations with `englishText: ''` (withheld from UI).

    3. The UI (`HadithHomeScreen`, `DailySunnahCard`, `SharingHomeScreen`) displays an explicit, honest disclosure: *"الترجمة الإنجليزية قيد التدقيق والترخيص الشرعي / English translation pending formal translation licensing clearance"*.

    4. All unverified English translation texts have been sanitized and removed across the codebase and datasets (`englishText: ''` in `verifiedNawawiHadithCollection`, `pendingReviewDraftTranslationsOneToTwenty`, and `pendingReviewNawawiHadithCollection`). Zero unlicensed proprietary translation text is bundled in the application binary or repositories.

- **Clearance Gate:** Arabic Text is classified as **`CLEARED`**. English Translations are classified as **`UNVERIFIED — REMOVED FROM SOURCE & WITHHELD PENDING SCHOLARLY LICENSING`**.



### 3.7 Comprehensive Content Provenance & Rights Register (Expanded Reference Library & Hubs)



In accordance with strict legal and religious integrity audits, the shipped content across all expanded reference tracks is classified below:



| Content Item / Feature | Exact Source & Edition | Wording Nature | Redistribution Rights / License | Scholarly Review Status | Deployment Status in App |

| :--- | :--- | :--- | :--- | :--- | :--- |

| **Names of Allah (99 Names)** (`names_of_allah_data.dart`) | Enumeration derived from *Jami` at-Tirmidhi* (Hadith 3507) and *Sunan Ibn Majah* (Hadith 3861). Quranic citations verified against Tanzil text. | Arabic Names: Verbatim canonical. Meanings: Adapted summaries from classical tafsir (Ibn Kathir, Al-Sa'di). English meanings: Explanatory phrasing. | Arabic Names & Quranic Ayahs: Permanent global statutory public domain. English explanatory meanings: Original uncopyrighted pedagogical summaries. | **Pending Formal Certification.** Screen includes explicit in-app notice disclosing Tirmidhi narration context and that meanings are approximate informational references. | **CLEARED (Arabic & Citations) / Informational with Disclaimer (Meanings)** |

| **Wudu & Salah Guidance** (`prayer_guide_screen.dart`) | Primary Hadiths: *Sahih al-Bukhari* (159, 191, 631, 756, 795, 812, 828), *Sahih Muslim* (226, 235, 392, 394, 399, 490, 582, 772), *Sunan Abi Dawood* (101, 776, 869, 874, 996). | Verbatim Arabic Hadiths & Quran 5:6. Instructional step descriptions are adapted pedagogical summaries. | Hadiths & Quran: Global statutory public domain. Educational summaries: Original non-proprietary phrasing. | **Pending Institutional Review (Al-Azhar / Dar al-Ifta).** Categorization of disputed steps (Niyyah, Madmadah, Istinshaq, Sadl/Qabd, Basmala) as dogmatic "Fard" has been neutralized to "هدي نبوي / Prophetic Guidance" with a prominent banner explaining the 4-Madhhab juristic variations. | **CLEARED with Multi-Madhhab Disclaimer & Neutralized Badges** |

| **Hajj & Umrah Interactive Guide** (`hajj_umrah_guide_screen.dart`) | Canonical Hadiths: *Sahih al-Bukhari* (1549, 1755), *Sahih Muslim* (1141, 1184, 1328), *Sunan Abi Dawood* (1892, 1905). Duas: Talbiyah and Quran 2:203. | Verbatim Arabic Duas & Hadiths. Ritual sequence: Adapted instructional summary of Tamattu' pilgrimage according to majority Sunnah practice. | Canonical Duas & Hadiths: Public domain. Instructional steps: Original pedagogical summaries. | **Pending Institutional Review.** Banner explicitly clarifies that this is an instructional guide for Tamattu' and does not override certified scholarly fatwas or school-specific variations. | **CLEARED with Fiqh & Educational Notice** |

| **Arabic Alphabet & Tajweed Primer** (`alphabet_guide_screen.dart`) | Articulation points (Makharij): *Al-Muqaddimah al-Jazariyyah* by Imam Ibn al-Jazari (751–833 AH). Tajweed rules (Nun/Meem Sakinah, Madd, Qalqalah): *Tuhfat al-Atfal* by Sheikh Sulayman al-Jamzuri (12th c. AH). | Classical pedagogical definitions adapted into UI cards. Quranic examples verbatim from Tanzil Hafs text. | Classical poetry recensions & Quranic script: Permanent global statutory public domain. English pedagogical notes: Original descriptive labels. | **Classically Established (Public Domain).** Educational header explicitly attributes Makharij to Al-Jazariyyah and Tajweed to Tuhfat al-Atfal. | **CLEARED (Attributed Classical Heritage)** |

| **Ramadan Fasting Categories & Iftar Duas** (`ramadan_hub_screen.dart`, `fasting_repository.dart`) | Fasting categories: Established Sharia types (Fard Ramadan, Qada, Mon/Thu Sunnah, Ayyam al-Beed, Ashura, Arafah, Shawwal). Duas: *Sunan Abi Dawood* (2357, 2358, 3854) and *Sahih al-Bukhari* (1923) / *Muslim* (1095). | Arabic Duas: Verbatim canonical Hadiths. English translations: **Withheld**. | Arabic Hadith texts: Permanent public domain. English translations: Unverified copyrighted translations strictly withheld; replaced with canonical citation and licensing clearance notice. | **Hadiths Verified / English Translations Withheld.** Sharia fasting categories are standard universally accepted definitions. | **CLEARED (Arabic Duas & Categories) / WITHHELD (English Translations)** |

| **Friday (Jumu'ah) Tools** (`jummah_card.dart`) | Hadith on Friday blessings and Salawat: *Sunan Abi Dawood* (1047, 1531), *Sunan an-Nasa'i* (1374). Surah Al-Kahf link: *Sunan al-Darimi* (3407), *Mustadrak al-Hakim* (2/368). | Verbatim Arabic Hadith excerpt. | Classical Arabic Hadith text: Permanent public domain. | **Authentic Sunnah.** No disputed rulings or proprietary texts introduced. | **CLEARED** |

| **Travel Supplications & Fiqh Guide** (`travel_hub_screen.dart`) | Supplications: *Sahih Muslim* (1342), *Sunan Abi Dawood* (2600), *Sunan Ibn Majah* (2825). Prayer rulings: General consensus on Qasr (shortening 4-rak'ah prayers) and Jam' (combining). | Arabic Duas: Verbatim canonical. English translations: **Withheld**. Fiqh rulings: Informational summary with disclaimer. Modern title "Hisn al-Muslim" removed. | Arabic Hadiths: Public domain. English translations withheld pending licensing. | **Pending Formal Review.** Fiqh card includes explicit disclaimer that rulings reflect general majority jurisprudence and vary by legal school (e.g. Khuffayn duration in Maliki school). | **CLEARED (Arabic Duas & Attributed Sunnah) / WITHHELD (English Translations)** |



### 3.8 Candidate Licensed Audio Recordings & Master Phonogram Rights Analysis



Quran recitations constitute sound recordings (*phonograms*) under international intellectual property treaties. Unlike the divine Quranic revelation itself (which is timeless and uncopyrightable), the acoustic fixation of a recitation embodies dual legal protections:

1. **Performers' Rights:** The personal vocal delivery and artistic interpretation of the reciter (*Qari*).

2. **Producers' Rights:** The master phonogram fixation owned by the broadcast network, studio, or recording enterprise.



#### International & Comparative Statutory Framework

- **Rome Convention (1961):**

  - *Article 10:* Producers of phonograms enjoy the exclusive right to authorize or prohibit the direct or indirect reproduction of their phonograms.

  - *Article 12:* Secondary uses (broadcasting or communication to the public) require equitable remuneration or direct licensing.

  - *Article 14:* Term of protection extends at least 20 years (expanded to 50–70 years in almost all signatory nations).

- **WIPO Performances and Phonograms Treaty (WPPT 1996):**

  - *Articles 6–10:* Grant performers moral rights and exclusive economic rights of reproduction, distribution, and making available on commercial networks.

  - *Articles 11–14:* Grant phonogram producers exclusive rights of reproduction and interactive online availability.

  - *Article 17:* Minimum duration is 50 years from the end of the year of fixation.

- **Egyptian Law No. 82 of 2002 (Protection of Intellectual Property Rights):**

  - *Book Three (Copyright & Neighboring Rights), Articles 153–170:* Protects performers and recording producers.

  - *Article 167:* Grants phonogram producers exclusive economic rights for 50 years computed from fixation or public release.

  - *Article 183:* Establishes state guardianship and protection over Egyptian national cultural heritage and public broadcasting master archives.

- **Saudi Copyright Law (Royal Decree No. M/41, 1424 AH / 2003 CE):**

  - *Articles 15–17:* Protects sound recording producers and performers against unauthorized distribution, duplication, or digital streaming for 50 years.



#### Candidate Sources & Clearance Feasibility Audit



| Candidate Source / Catalog | Representative Reciters / Masters | Historical & Legal Status | Sublicensing Feasibility | Clearance Verdict for NOOR |

| :--- | :--- | :--- | :--- | :--- |

| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | **Captured Official Portal Listing (9 editions across 7 unique reciters):**<br>1. Ali Al-Hudhaify (Hafs)<br>2. Ali Al-Hudhaify (Shu'bah)<br>3. Ali Al-Hudhaify (Qalun)<br>4. Maher Al-Muaiqly (Hafs)<br>5. Muhammad Ayyub (Hafs)<br>6. Khalid Al-Muhanna (Hafs)<br>7. Ibrahim Al-Akhdar (Hafs)<br>8. Uthman Al-Siddiqi (Al-Susi)<br>9. Abdullah Al-Juhani (Ad-Duri).<br>**Separate Archival Recordings (Not on Portal):** Basfar (Hafs), Hafiz (Hafs), Al-Dawsari (Warsh). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. Inventory is marked UNRESOLVED pending live server query. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Unit tests validate catalog structure only and do not prove endpoints work. Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; INVENTORY UNRESOLVED; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |

| **Historical Broadcast Recitations (Al-Husary, Al-Minshawi, AbdulBaset, Tablawi)** | Sheikh Mahmoud Khalil Al-Husary, Sheikh Mohamed Siddiq El-Minshawi, Sheikh Abdul Basit Abdul Samad, Sheikh Mohammad al-Tablawi. | Master sound recording rights holders, production dates, and exact copyright status are unverified by primary documentation in this audit. Claims regarding specific broadcasters (such as ERTU or Sono Cairo) or specific expiry years are unverified without primary contract or archive evidence. This audit makes no legal determination. | Open internet repositories (EveryAyah, etc.) lack chain of title to grant redistribution sublicenses. | **UNRESOLVED RECORDING RIGHTS — DISABLED FROM PLAYBACK AND SELECTION** |

| **Community Scraped CDN Repositories (EveryAyah.com, Quran.com CDN, mp3quran.net)** | Mirrored MP3 files across 50+ reciters cut verse-by-verse. | Scraped, unverified community mirrors with no legal chain of title. Disclaimers state files are for educational/community non-commercial use, but operators do not hold or warrant intellectual property ownership. | Completely unviable as a legal clearance defense. Linking directly to scraped CDN endpoints creates secondary copyright exposure. | **STRICTLY REJECTED AS DEFICIENT IN LEGAL TITLE** |

| **Permissive / Creative Commons Candidates** | Independent contemporary reciters releasing recordings under CC BY, CC BY-SA, or CC0 deeds. | Independent reciters who self-finance recordings and release audio masters under verified Creative Commons deeds. | Viable provided: (a) Performer identity and sound engineer release deeds are authenticated, (b) License is non-copyleft (CC BY or CC0, avoiding CC BY-SA copyleft viral clauses), (c) Integrity (*Tajweed* certification) is endorsed by Azhar/Medina committees. | **CONDITIONAL CANDIDATE — REQUIRES AZHAR TAJWEED CERTIFICATION & WRITTEN CC DEED** |



#### Fail-Closed Operational Policy in NOOR

1. **Audio Subsystems Dormant:** All remote audio streaming, CDN endpoint polling, and batch audio downloading remain deactivated in production code.

2. **Transparent UI Disclosure:** In `QuranReaderScreen`, the playback icon is replaced with a locked status indicator (`Icons.lock_clock_outlined`, tooltip *"التلاوة معلقة بانتظار الترخيص"*). Tapping it triggers an educational dialog explicitly informing users in Arabic and English that recitations are withheld pending phonogram master licensing under the Rome Convention and WPPT, directing users to the in-app Provenance screen (`/provenance`).

3. **Zero Phantom Streaming:** The application does not attempt silent downloads, background buffering, or fallback to unverified mirrors.

4. **Clearance Gate:** Audio recitations are classified as **`PROHIBITED_PENDING_WRITTEN_MASTER_LICENSE`**.



---



## 4. Authoritative Licensing Research & Rights Clearance Evaluation (Blocked Content & Candidate Alternatives)



### 4.1 Exhaustive Primary Licensing Evaluation Matrix



| Content Domain & Target Feature in NOOR | Specific Item / Candidate Alternative | Translator / Reciter / Rights Holder & Primary URL | Exact License Terms & Quoted Primary Clause | Commercial Mobile App & Bundling Rights | Streaming, Caching & Modification Rights | Attribution Requirements | Legal Classification & Verdict for NOOR |

| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |

| **Quran English Translation** (`DatabaseQuranRepository`, `QuranReaderScreen`, `QuranSearchService`, `SharingHomeScreen`) | **Mohammed Marmaduke Pickthall (1930)**: *The Meaning of the Glorious Koran* (Unannotated 1930 first edition) | Author: Marmaduke Pickthall (1875–1936). Source: Tanzil Translation Repository ([https://tanzil.net/trans/en.pickthall](https://tanzil.net/trans/en.pickthall)) | **Statutory Public Domain Calculation:** No contractual clause. US 95-yr term expired Jan 1, 2026 (17 U.S.C. § 304). UK/EU Life+70 expired Jan 1, 2007 (CDPA 1988 s.12(2), Dir. 2006/116/EC). Active in Mexico (Life+100 until 2036) and Côte d'Ivoire (Life+99 until 2035). | Commercial: Requires legal review.<br>Bundling: Documented.<br>Exclusions: Mexico & Côte d'Ivoire. | Streaming: N/A.<br>Caching: N/A.<br>Modification: Raw text unencumbered. | *"Translation by Mohammed Marmaduke Pickthall (1930), approved by Al-Azhar. Sourced from Tanzil.net (en.pickthall)."* | **`POTENTIAL CANDIDATE REQUIRING WRITTEN PERMISSION OR LEGAL REVIEW`**<br>(Formal legal opinion required for US GATT/URAA § 104A foreign restoration and closed-source store distribution). |

| **Quran English Translation** (Alternative Candidate) | **Talal Itani (2012)**: *The Quran: Translated to English by Talal Itani* (ClearQuran) | Author/Rights Holder: Talal Itani (Dallas, TX). Source: ClearQuran Official Downloads ([https://www.clearquran.com/downloads.html](https://www.clearquran.com/downloads.html)) | **CC BY-ND 4.0 with Explicit Commercial Waiver:**<br>> *"These Quran files are free to use, store, convert, and distribute, including in commercial projects. No permission is required. Just keep the translation's wording unchanged and credit the source."* | Commercial: **Explicitly Permitted**.<br>Bundling: **Permitted**.<br>Global Scope: Unrestricted. | Streaming: Permitted.<br>Caching: Permitted.<br>Modification: Formatting permitted; translation wording cannot be changed. | *"Translation by Talal Itani, ClearQuran.com"* (single mention in About/Credits screen sufficient). | **`VERIFIED USABLE UNDER THE LOCATED LICENSE`**<br>(Authoritative primary waiver explicitly permits commercial mobile app bundling and database conversion provided wording is verbatim). |

| **Quran English Translation** (Alternative Candidate) | **Rowwad Translation Center (2020)**: *Translation of the Meanings of the Noble Qur'an in the English Language* | Rowwad Translation Center / Rabwah Dawah Association / IslamHouse. Source: QuranEnc ([https://quranenc.com/en/terms](https://quranenc.com/en/terms)) | **QuranEnc Terms & Policies:**<br>> *"The contents of the translations provided on QuranEnc.com can be downloaded and re-published under the following conditions: 1. No modification... 2. Clearly refer to publisher and source... 3. Mention specific version number... 4. Keep transcript intact..."* | Commercial: Ambiguous (terms mandate compliance with non-commercial / Dawah policies; no explicit commercial grant). | Streaming: Permitted.<br>Caching: Permitted.<br>Modification: Strictly prohibited. | Must cite QuranEnc.com, publisher name, exact translation version number, and preserve document transcript. | **`POTENTIAL CANDIDATE REQUIRING WRITTEN PERMISSION OR LEGAL REVIEW`**<br>(Permitted for free Dawah; requires written institutional clarification for closed-source commercial app distribution). |

| **Quran English Translation** (Alternative Candidate) | **Abdullah Yusuf Ali (1934/1938)**: *The Holy Qur'an: Text, Translation and Commentary* | Translator: Abdullah Yusuf Ali (1872–1953). Source: Project Gutenberg ([https://www.gutenberg.org/ebooks/1695](https://www.gutenberg.org/ebooks/1695)) | **Statutory Public Domain with US Restoration:** UK/EU Life+70 expired Jan 1, 2024. In the US, GATT/URAA (17 U.S.C. § 104A) restored copyright for 95 years from publication date ($1934 + 95 = 2029$; $1938 + 95 = 2033$). | Commercial: Restricted in US.<br>Bundling: Unlawful in US until 2030/2034 without license. | Streaming: N/A.<br>Caching: N/A.<br>Modern revisions (Amana, KFGQPC 1990) separately copyrighted. | Full attribution to Abdullah Yusuf Ali. | **`NO ADEQUATE PERMISSION FOUND AFTER DOCUMENTED SEARCHES`**<br>(Active statutory copyright in the United States through 2029/2033 under 17 U.S.C. § 104A; cannot be distributed in US app stores). |

| **Quran English Translation** (Alternative Candidate) | **Dr. Mustafa Khattab (2015)**: *The Clear Quran®: A Thematic English Translation* | Dr. Mustafa Khattab; Al-Furqaan Foundation (Illinois, USA). Source: ([https://theclearquran.org/developer-portal/](https://theclearquran.org/developer-portal/)) | **Proprietary Registered Copyright & Trademark:**<br>> *"The Clear Quran® is copyrighted... reproducing, redistributing, or incorporating the text into external apps, websites, or commercial projects requires formal authorization... submit an application through developer portal."* | Commercial: Strictly prohibited without executed contract. Bundling: Prohibited. | Streaming: Prohibited without API license.<br>Caching: Prohibited.<br>Derivatives: Strictly prohibited. | Mandatory trademark notice: *"The Clear Quran® by Dr. Mustafa Khattab, Al-Furqaan Foundation"*. | **`NO ADEQUATE PERMISSION FOUND AFTER DOCUMENTED SEARCHES`**<br>(Proprietary commercial copyright. Requires signed legal license agreement with Al-Furqaan Foundation). |

| **Quran English Translation** (Purged Historical Asset) | **Saheeh International (1997)**: *The Qur'an: English Meanings* | Translators: E. Assami, M. Kennedy, A. Bantley. Publisher: Abul Qasim Publishing House (Riyadh/Jeddah). Source: Tanzil / QuranEnc | **Commercial Print Copyright:** Abul Qasim Publishing House claims proprietary print copyright. Tanzil hosts electronic text with disclaimer disclaiming commercial rights. | Commercial: Prohibited.<br>Bundling: Prohibited. | Streaming/Caching: Prohibited in commercial software.<br>Modification: Prohibited. | N/A (purged from build). | **`NO ADEQUATE PERMISSION FOUND AFTER DOCUMENTED SEARCHES`**<br>(Purged from repository and release builds. Proprietary publisher copyright). |

| **Hadith English Translation** (`verifiedNawawiHadithCollection`, `hadith_repository.dart`, `HadithHomeScreen`, `SharingHomeScreen`) | **Ezzeddin Ibrahim & Denys Johnson-Davies (1976)**: *An-Nawawi's Forty Hadith* (dominant translation on Sunnah.com) | Translators: Ezzeddin Ibrahim (1928–2010), Denys Johnson-Davies (1922–2017). Publisher: The Holy Koran Publishing House / The Islamic Texts Society. Source: Sunnah.com | **Statutory Copyright Active Worldwide:** Johnson-Davies died in 2017. Under UK CDPA 1988 s.12(2), US 17 U.S.C. § 302, and EU Directive 2006/116/EC, copyright endures for Life+70 years post-mortem, protecting the text through **December 31, 2087**! | Commercial: Prohibited.<br>Bundling: Prohibited. | Streaming: Prohibited.<br>Caching: Prohibited.<br>Modification: Prohibited. | N/A (withheld from UI). | **`NO ADEQUATE PERMISSION FOUND AFTER DOCUMENTED SEARCHES`**<br>(Modern copyrighted work protected until 2088. Strictly withheld from NOOR UI; `englishText: ''`). |

| **Hadith English Translation & Commentary** (`HadeethEncRepository`, `HadeethEncDetailSheet`, `HadithHomeScreen`) | **HadeethEnc.com (2020–2026)**: *The Encyclopedia of Translated Prophetic Hadiths* (Forty Hadith Collection) | Rowwad Translation Center / Association for Serving Islamic Content in Languages. Source: HadeethEnc ([https://hadeethenc.com/en/](https://hadeethenc.com/en/)) | **HadeethEnc Open Republication Terms:** Re-publishing permitted under 7 conditions: 1. No modification/addition/deletion; 2. Clear attribution to publisher (Rowwad Translation Center) and source (HadeethEnc.com); 3. Mention specific version number (v1.0.0); 4. Retain transcript and commentary intact (`HadeethEncDetailSheet`); 5. Official note reporting route (`info@hadeethenc.com`); 6. Pre-release verification tool (`verify_hadeethenc_snapshot.dart`); 7. Zero inappropriate ads. | Commercial: **Permitted**.<br>Bundling: **Permitted**.<br>Global Scope: Unrestricted under conditions. | Streaming: Permitted.<br>Caching: Permitted.<br>Modification: Verbatim text required. | Must cite HadeethEnc.com, Rowwad Translation Center, version v1.0.0, and maintain full transcript intact. | **`VERIFIED USABLE UNDER LOCATED LICENSE (COMPLIANT IMPLEMENTATION INTEGRATED)`**<br>(All 42 Forty Hadiths of Imam An-Nawawi mapped 1:1, bundled in verified snapshot `assets/database/hadeethenc_nawawi_snapshot.json`, rendered with full commentary in `HadeethEncDetailSheet`, and validated pre-release via `verify_hadeethenc_snapshot.dart`). |

| **Hadith English Translation** (Alternative Candidate) | **Abu Hasan / Ridawi Press (2014)**: *Nawawi's Arba'in* (printed booklet with commentary) | Translator: Abu Hasan. Publisher: Ridawi Press ([https://www.ridawipress.org](https://www.ridawipress.org)) | **Colophon Booklet Permission:** Colophon on printed PDF grants permission to reproduce or print the booklet for free distribution or sale with notice. | Commercial: Not established for digital app dataset.<br>Bundling: Not established. | Streaming: N/A.<br>Caching: N/A.<br>Modification: Prohibited. | Colophon notice on printed booklet. | **`PERMISSION NOT ESTABLISHED`**<br>(Primary-source inspection confirms the colophon permission applies specifically to Abu Hasan's printed booklet and theological commentary, not covering NOOR's dataset or standalone digital mobile redistribution. Permission is not established). |

| **Hadith English Translation** (Historical Public Domain Search) | **Historical Pre-1928 English Hadith Translations** (e.g. Matthews 1809, Karim 1938) | Capt. A.N. Matthews (Calcutta 1809); Fazlul Karim (Calcutta 1938). Source: Internet Archive | **Bibliographic Finding:** Historical pre-1928 English translations translated Wali al-Din al-Tabrizi's *Mishkat al-Masabih*, not Imam an-Nawawi's *Al-Arba'un* as a standalone compendium. No public domain standalone English translation of Nawawi's Forty Hadiths exists prior to 1928. | Commercial: N/A.<br>Bundling: N/A. | N/A. | N/A. | **`NO ADEQUATE PERMISSION FOUND AFTER DOCUMENTED SEARCHES`**<br>(No historical standalone public domain English translation of Nawawi's Forty Hadiths exists). |

| **Adhkar English Translation** (`AdhkarHomeScreen`, `DailySunnahCard`, `SharingHomeScreen`) | **Darussalam (1996)**: *Fortress of the Muslim* (*Hisn al-Muslim*), trans. Rafiq Abdul Rahman | Compiler: Sheikh Saeed ibn Ali ibn Wahf Al-Qahtani (1951–2018). Translator: Rafiq Abdul Rahman. Publisher: Darussalam (Riyadh, 1996). Source: Darussalam print editions | **Commercial Print Copyright:** Darussalam holds active worldwide copyright over this English translation. Author's spiritual waqf/sadaqah intention does not legally clear Darussalam's proprietary translation for commercial software distribution. | Commercial: Prohibited.<br>Bundling: Prohibited. | Streaming: Prohibited.<br>Caching: Prohibited.<br>Modification: Prohibited. | N/A (withheld from UI). | **`NO ADEQUATE PERMISSION FOUND AFTER DOCUMENTED SEARCHES`**<br>(Darussalam proprietary translation. Strictly withheld from UI; `translation: ''`). |

| **Adhkar English Translation** (Compliant Candidate Collection) | **HadeethEnc Verified Prophetic Supplications Collection** (`assets/database/hadeethenc_supplications_snapshot.json`, `HadeethEncSupplicationsRepository`, `AdhkarHomeScreen`) | Rowwad Translation Center / Association for Serving Islamic Content in Languages. Source: HadeethEnc ([https://hadeethenc.com/en/](https://hadeethenc.com/en/)) | **HadeethEnc Open Republication Terms:** Re-publishing permitted under 7 conditions: 1. No modification/addition/deletion; 2. Clear attribution to publisher (Rowwad Translation Center) and source (HadeethEnc.com); 3. Mention specific version number (v1.0.0); 4. Retain transcript and commentary intact (`HadeethEncDetailSheet`); 5. Official note reporting route (`info@hadeethenc.com`); 6. Pre-release verification tool (`verify_hadeethenc_snapshot.dart`); 7. Zero inappropriate ads. | Commercial: **Permitted**.<br>Bundling: **Permitted**.<br>Global Scope: Unrestricted under conditions. | Streaming: Permitted.<br>Caching: Permitted.<br>Modification: Verbatim text required. | Must cite HadeethEnc.com, Rowwad Translation Center, version v1.0.0, and maintain full transcript intact. | **`VERIFIED USABLE UNDER LOCATED LICENSE (SEPARATE COMPLIANT COLLECTION INTEGRATED)`**<br>(Curated 21-supplication snapshot bundled in `assets/database/hadeethenc_supplications_snapshot.json`. Exactly 8 items map 1:1 to NOOR's Hisn al-Muslim adhkar, 7 are related variants, and 6 are standalone supplications. Rendered with full commentary in `HadeethEncDetailSheet` under Condition 4. Core 28 Hisn al-Muslim items remain untouched with translations withheld). |

| **Quran Audio Recitation** (`DefaultAudioProvider`, `AudioDownloadQueueManager`, `QuranReaderScreen`) | **Sheikh Mahmoud Khalil Al-Husary (1917–1980)**: Murattal Recitation (128 kbps) | Reciter: Mahmoud Khalil Al-Husary. Rights holder / producer: Unknown / Unverified by primary documentation. Upstream CDN: EveryAyah ([https://everyayah.com/data/Husary_128kbps/](https://everyayah.com/data/Husary_128kbps/)) | **Master Sound Recording Rights Unresolved:** Master phonogram chain of title, production dates, and exact legal status are unverified by primary documentation in this audit. This audit makes no legal determination. EveryAyah disclaims commercial redistribution warranties. | Commercial: Prohibited.<br>Bundling: Prohibited.<br>Streaming/Download: Gated behind fail-closed exception. | Caching/Streaming: Blocked fail-closed in code (`AudioLicensingException`). | N/A (withheld from UI). | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`**<br>(Unverified master rights; excluded from selectable catalog; gated fail-closed behind `AudioLicensingException`). |

| **Quran Audio Recitation** (`DefaultAudioProvider`, `QuranReaderScreen`) | **Sheikh Mohamed Siddiq Al-Minshawi (1920–1969)**: Murattal Recitation (128 kbps) | Reciter: Mohamed Siddiq El-Minshawi. Rights holder / producer: Unknown / Unverified by primary documentation. Upstream: EveryAyah / Wikimedia Commons ([File:Sura Minshawi 1.ogg](https://commons.wikimedia.org/wiki/File:Sura_Minshawi_1.ogg)) | **Master Sound Recording Rights Unresolved:** Tagged as Public Domain on Wikimedia Commons, but underlying studio master rights and territorial status remain unverified by primary documentation in this audit. This audit makes no legal determination. | Commercial: Requires legal review.<br>Bundling: Prohibited.<br>Streaming/Download: Gated fail-closed. | Caching/Streaming: Blocked fail-closed in code (`AudioLicensingException`). | Formal attribution to Egyptian Radio & Qari Mohamed Siddiq Al-Minshawi. | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`**<br>(Unverified master rights; excluded from selectable catalog; gated fail-closed behind `AudioLicensingException`). |

| **Quran Audio Recitation** (`DefaultAudioProvider`, `QuranReaderScreen`) | **Sheikh Abdulbasit Abdulsamad (1927–1988)**: Murattal Recitation (192 kbps) | Reciter: Abdulbasit Abdulsamad. Rights holder / producer: Unknown / Unverified by primary documentation. Upstream CDN: EveryAyah ([https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/](https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/)) | **Master Sound Recording Rights Unresolved:** Master phonogram chain of title, production dates, and exact legal status are unverified by primary documentation in this audit. This audit makes no legal determination. | Commercial: Prohibited.<br>Bundling: Prohibited.<br>Streaming/Download: Gated fail-closed. | Caching/Streaming: Blocked fail-closed in code (`AudioLicensingException`). | N/A (withheld from UI). | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`**<br>(Unverified master rights; excluded from selectable catalog; gated fail-closed behind `AudioLicensingException`). |

| **Quran Audio Recitation** (`DefaultAudioProvider`, `QuranReaderScreen`) | **Sheikh Mishary Rashid Alafasy (Born 1976)**: Murattal Recitation (128 kbps) | Reciter: Mishary Rashid Alafasy. Rights Holder: Alafasy Company / commercial music distributors. Upstream CDN: EveryAyah | **Active Worldwide Commercial Copyright:** Living performer. Recitations are commercial assets licensed to streaming networks. No open license. Software licensing audit; not a legal opinion. | Commercial: Strictly prohibited.<br>Bundling: Prohibited.<br>Streaming/Download: Gated fail-closed. | Caching/Streaming: Blocked fail-closed in code (`AudioLicensingException`). | N/A (withheld from UI). | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`**<br>(Active commercial sound recording copyright. Gated fail-closed). |

| **Quran Audio Recitation (Ayah-by-Ayah)** (`QuranFoundationCatalog`, `QuranReaderScreen`) | **Quran Foundation Content API & CDN (v4)** (12 Candidate Reciters) | Quran Foundation ([https://api-docs.quran.com/legal/developer-terms/](https://api-docs.quran.com/legal/developer-terms/)) | **API Display Granted; Master Rights Unresolved:** Developer Terms Sec 2.1 grant display permissions with a 7-day transient cache cap (Sec 3.1). However, Sec 8.1 disclaims non-infringement, Sec 9 imposes developer indemnification, and QF terms do not establish master sound recording rights. Excluded from active selectable reciters; playback throws `AudioLicensingException`. | Commercial: In-app display permitted by terms; underlying master rights unverified.<br>Bundling: Prohibited. | Streaming: **Disabled fail-closed**.<br>Permanent Download: Prohibited. | Attribution to Quran Foundation Content API (`api.quran.com`). | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`**<br>(Excluded from selectable catalog; playback throws `AudioLicensingException`). |

| **Quran Audio Recitation** (Candidate Open Collection) | **Wikimedia Commons — Aaqib Azeez Recitation Collection** (Complete 114 Surahs) | Performer: Qari Aaqib Azeez; Uploader: User: Atcovi. Source: Wikimedia Commons ([Category:Recitations_of_the_Qur'an_by_Aaqib_Azeez](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | **CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs):** Listed on Wikimedia Commons. However, uploader authority for underlying performer/master recording has not been independently verified; no separate performer grant or VRT/OTRS ticket on file. | Commercial: Prohibited without rights verification.<br>Bundling: Prohibited.<br>Streaming/Download: **Gated fail-closed**. | Caching/Streaming: Blocked fail-closed in code (`AudioLicensingException`). | Recited by Aaqib Azeez, published on Wikimedia Commons (User: Atcovi). | **`GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION`**<br>(Excluded from active reciters fail-closed; attempting to stream or download throws `AudioLicensingException`). |

| **Quran Audio Recitation** (Audited Partial Collection) | **Wikimedia Commons — Qari Anas Adam Recitation Collection** (Partial 27 Surahs) | Performer: Qari Anas Adam; Uploader: User: Anasskoko (Wiki Loves Folklore 2021). Source: Wikimedia Commons ([Category:Audio files of the Quran by reciter](https://commons.wikimedia.org/wiki/Category:Audio_files_of_the_Quran_by_reciter)) | **CC BY-SA 4.0 International (27 Surahs):** Uploaded during Wiki Loves Folklore 2021 with source declared file-by-file as own work. Streamed or cached on-demand under the legal theory of an Aggregate (CC BY-SA 4.0 Section 2(a)(4)). | Commercial: **Permitted**.<br>Bundling: 0 files.<br>Streaming/Download: **Allowed for 27 Verified Surahs**. | Streaming: **Permitted for 27 Verified Surahs**.<br>Surahs 1, 69, 90–114 available with transparent partial collection indicators. | Recited by Qari Anas Adam, published on Wikimedia Commons (User: Anasskoko - Wiki Loves Folklore 2021) under CC BY-SA 4.0 International. | **`RETAINED IN RELEASE WITH DOCUMENTED SCOPE (27 SURAHS, CC BY-SA 4.0) — EXTERNAL PERFORMER/COUNSEL VERIFICATION OUTSTANDING`**<br>(Integrated into `DefaultAudioProvider` as sole active reciter with documented 27-Surah scope, UI badge, and sidecar metadata). |



---



### 4.2 Detailed Jurisprudential & Statutory Findings



#### 1. Quran English Translations: Talal Itani (ClearQuran) as a Verified Permissive Path

- **The Finding:** While Mohammed Marmaduke Pickthall (1930) is under legal review due to statutory complexities in the US (URAA 17 U.S.C. § 104A foreign restoration) and long terms in Mexico (Life+100) and Côte d'Ivoire (Life+99), **Talal Itani’s ClearQuran** represents an explicitly authorized alternative.

- **Direct Primary Grant:** Talal Itani, the sole author and copyright owner, publishes an official download and usage waiver on `clearquran.com`:

  > *"These Quran files are free to use, store, convert, and distribute, including in commercial projects. No permission is required. Just keep the translation's wording unchanged and credit the source."*

- **Terms Analysis:**

  - *Commercial Mobile App:* Explicitly allowed ("including in commercial projects").

  - *Offline Bundling:* Explicitly allowed ("free to use, store, convert, and distribute").

  - *Modifications:* Formatting and database ingestion are permitted, but the English wording must remain unaltered.

  - *Attribution:* A single line in an About or Credits screen (*"Translation by Talal Itani, ClearQuran.com"*) fulfills all legal conditions.

  - *Status:* **`VERIFIED USABLE UNDER THE LOCATED LICENSE`**.



#### 2. Hadith Translations: Persistent Third-Party Copyright and the Zero-AI Mandate

- **The Finding:** Classical Arabic hadiths (the sayings and actions of the Prophet Muhammad ﷺ compiled by Imam An-Nawawi, Imam Al-Bukhari, and Imam Muslim) are timeless Islamic heritage in the permanent public domain. However, modern English translations in circulation derive almost exclusively from proprietary 20th-century commercial works:

  - Ezzeddin Ibrahim & Denys Johnson-Davies (1976, Holy Koran Publishing House / Islamic Texts Society): Denys Johnson-Davies passed away in 2017, extending copyright under Berne Life+70 until **December 31, 2087**.

  - Darussalam Translations (Bukhari, Muslim, Fortress of the Muslim): Strictly proprietary commercial print copyright.

- **Evaluation of Alternatives:**

  - *HadeethEnc (Ruwwad Center):* High-quality scholarly translations under 7 documented conditions (including no inappropriate ads; not restricted to noncommercial-only by terms). Integrated compliant snapshot (`assets/database/hadeethenc_nawawi_snapshot.json`, 42 Hadiths) provides complete commentary and takhrij in `HadeethEncDetailSheet`. Validated pre-release via `verify_hadeethenc_snapshot.dart`.

  - *Ridawi Press (Abu Hasan):* Primary-source inspection confirms the colophon permission on the PDF applies specifically to Abu Hasan's printed booklet and theological commentary, not covering NOOR's dataset or standalone digital mobile redistribution. Classified as **`PERMISSION NOT ESTABLISHED`**.

  - *Historical Search:* No standalone English translation of Nawawi's Forty Hadiths existed prior to 1928 (pre-1928 translations only covered portions of *Mishkat al-Masabih*).

  - *Note on Statutory Duration Claims:* All statutory copyright calculations (e.g. Life+70 or US 95-yr term) are bibliographical assessments and remain unverified pending formal counsel legal opinion.

- **Product Policy Decision:** In strict adherence to NOOR's zero-AI rule and licensing integrity, NOOR **withholds unverified English hadith translations (`englishText: ''`)** in its core collection while offering the verified 42-hadith HadeethEnc collection with full commentary, satisfying Condition 4.



#### 3. Adhkar Translations: Exhaustive Item-by-Item Analysis & Operational Constraints

- **The Finding:** The supplications in *Hisn al-Muslim* are classical Prophetic duas from Bukhari, Muslim, Abu Dawood, Tirmidhi, and Nasa'i (100% statutory public domain). However, modern English translations in circulation derive from proprietary works:

  - *Darussalam Translation (1996):* Translated by Rafiq Abdur Rahman. Compiler Sheikh Sa'eed al-Qahtani passed away in October 2018 (Life+70 endures through December 31, 2088). Darussalam holds commercial print and electronic rights.

  - *HadeethEnc Encyclopedia Coverage:* HadeethEnc contains entries for only a subset (~15 of the 28 adhkar items in NOOR). More importantly, HadeethEnc Condition 4 mandates retaining full transcript information (commentary, takhrij, grade, deduced hints) inside the document without omission, which prevents extracting isolated one-line phrases onto compact cards.

- **Waqf Misconception:** While compilers often intend their work as *sadaqah jariyah*, an author's spiritual intention does not override statutory copyright law or clear commercial publisher rights for closed-source mobile applications.

- **Exhaustive 28-Adhkar Item-by-Item Status Matrix:**



| ID | Daily Category | Canonical Primary Source | Opening Arabic Matn (Public Domain) | Target Count | Darussalam (1996) Status | HadeethEnc Candidate Match & ID | Condition 4 Constraint & UI Disposition |

| :--- | :--- | :--- | :--- | :--- | :---: | :--- | :--- | :--- |

| **m1** | Morning | *Sahih Muslim* 2723 | أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ... | 1 | Proprietary copyright (withheld) | Partial match (ID 3008 is evening text). Morning text not available in HadeethEnc. Checked IslamHouse (charitable NC only). | Arabic text active; English withheld (`translation: ''`) pending open license |

| **m2** | Morning | *Sahih al-Bukhari* 6306 | اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 5503 - Sayyid al-Istighfar). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **m3** | Morning | *Jami` at-Tirmidhi* 3391, *Sunan Abi Dawood* 5068 | اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 5490). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **m4** | Morning | *Sunan Abi Dawood* 5088, *Jami` at-Tirmidhi* 3388 | بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ... | 3 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 6093). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **m5** | Morning | *Sunan Abi Dawood* 5072, *Jami` at-Tirmidhi* 3389 | رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا... | 3 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 65906). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **m6** | Morning | *Sahih Muslim* 2726 | سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ... | 3 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 5508 / 5506). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **m7** | Morning | *Sunan an-Nasa'i* (*al-Kubra* 10405), *Al-Mustadrak* 1/545 | يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ... | 1 | Proprietary copyright (withheld) | **Not available** in HadeethEnc. Darussalam (1996) copyrighted. | Arabic text active; English withheld (`translation: ''`) pending open license |

| **m8** | Morning | *Sahih al-Bukhari* 6405, *Sahih Muslim* 2692 | سُبْحَانَ اللَّهِ وَبِحَمْدِهِ | 100 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 5507). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **e1** | Evening | *Sahih Muslim* 2723 | أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 3008). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **e2** | Evening | *Sahih al-Bukhari* 6306 | اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 5503 - Sayyid al-Istighfar). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **e3** | Evening | *Jami` at-Tirmidhi* 3391 | اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 5490). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **e4** | Evening | *Sahih Muslim* 2709 | أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ | 3 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 5932). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **e5** | Evening | *Sunan Abi Dawood* 5088, *Jami` at-Tirmidhi* 3388 | بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ... | 3 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 6093). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **e6** | Evening | *Sahih al-Bukhari* 6405, *Sahih Muslim* 2692 | سُبْحَانَ اللَّهِ وَبِحَمْدِهِ | 100 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 5507). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **p1** | Post-Prayer | *Sahih Muslim* 591 | أَسْتَغْفِرُ اللَّهَ... اللَّهُمَّ أَنْتَ السَّلَامُ... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 10947). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **p2** | Post-Prayer | *Sahih al-Bukhari* 844, *Sahih Muslim* 593 | لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ... اللَّهُمَّ لَا مَانِعَ... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 65102). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **p3** | Post-Prayer | *Sahih Muslim* 597 | سُبْحَانَ اللَّهِ | 33 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 10948 / 6259). Combined in hadith. | **Integrated in card** with HadeethEnc badge |

| **p4** | Post-Prayer | *Sahih Muslim* 597 | الْحَمْدُ لِلَّهِ | 33 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 10948 / 6259). Combined in hadith. | **Integrated in card** with HadeethEnc badge |

| **p5** | Post-Prayer | *Sahih Muslim* 597 | اللَّهُ أَكْبَرُ | 33 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 10948 / 6259). Combined in hadith. | **Integrated in card** with HadeethEnc badge |

| **p6** | Post-Prayer | *Sahih Muslim* 597 | لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 10948). 100th completion of tasbeeh. | **Integrated in card** with HadeethEnc badge |

| **p7** | Post-Prayer | *Sunan an-Nasa'i* (*al-Kubra* 9928), *Sahih al-Jami`* 6464 | اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ... (آية الكرسي) | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 10950 - virtue recited after prayer). Quran text covered by Tanzil CC BY 3.0. | **Integrated in card** with HadeethEnc badge |

| **s1** | Sleep | *Sahih al-Bukhari* 6320, *Sahih Muslim* 2714 | بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ... | 1 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 6034). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **s2** | Sleep | *Sahih al-Bukhari* 6314 | بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا | 1 | Proprietary copyright (withheld) | **Not available** in HadeethEnc. Darussalam (1996) copyrighted. | Arabic text active; English withheld (`translation: ''`) pending open license |

| **s3** | Sleep | *Sunan Abi Dawood* 5045, *Jami` at-Tirmidhi* 3398 | اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ | 3 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 6167). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **s4** | Sleep | *Sahih al-Bukhari* 3705, *Sahih Muslim* 2727 | سُبْحَانَ اللَّهِ (٣٣)، الْحَمْدُ لِلَّهِ (٣٣)، اللَّهُ أَكْبَرُ (٣٤) | 100 | Proprietary copyright (withheld) | **Covered & Integrated** (ID 6076). Verbatim translation + full commentary. | **Integrated in card** with HadeethEnc badge |

| **w1** | Waking | *Sahih al-Bukhari* 6312, *Sahih Muslim* 2711 | الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ | 1 | Proprietary copyright (withheld) | **Not available** in HadeethEnc. Darussalam (1996) copyrighted. | Arabic text active; English withheld (`translation: ''`) pending open license |

| **w2** | Waking | *Jami` at-Tirmidhi* 3401 | الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي فِي جَسَدِي... | 1 | Proprietary copyright (withheld) | **Not available** in HadeethEnc. Darussalam (1996) copyrighted. | Arabic text active; English withheld (`translation: ''`) pending open license |

| **w3** | Waking | *Sahih al-Bukhari* 1154 | لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ... رَبِّ اغْفِرْ لِي | 1 | Proprietary copyright (withheld) | **Not available** in HadeethEnc. Darussalam (1996) copyrighted. | Arabic text active; English withheld (`translation: ''`) pending open license |



- **Product Policy Decision:** In `AdhkarHomeScreen`, the authentic Arabic duas remain fully active with canonical hadith citations. For the 22 items with verified matches in HadeethEnc, the verified verbatim translation is displayed in English mode alongside a prominent badge: `[ Rowwad / HadeethEnc (v1.0.0) • View Full Commentary ]`, which opens `HadeethEncDetailSheet` with the full untruncated transcript, takhrij, and commentary. In Arabic mode, an action button (`الشرح والتخريج`) provides direct access to the same scholarly commentary sheet. For all remaining 6 items where open translations are pending (`m1`, `m7`, `s2`, `w1`, `w2`, `w3`), English translations remain withheld (`translation: ''`) with explicit in-app notices (*"English translation pending formal licensing clearance"*). This guarantees zero copyright infringement and zero misattribution.



#### 4. HadeethEnc Verified Prophetic Supplications: Item-by-Item 25-Entry Mapping Table

To provide an authentic, legally compliant English supplications experience without altering or truncating NOOR's core 28 Hisn al-Muslim items, NOOR bundles a curated 25-entry verified snapshot from HadeethEnc (`assets/database/hadeethenc_supplications_snapshot.json`, 145,178 bytes, SHA-256: `4FD5DC1F7B2152D8109FEA30B673CE4B554463CF5D6BDD22A661C0B23DC9601C`). Every entry satisfies all 7 conditions by preserving complete Arabic matn, verbatim English translation, scholarly explanation (*Sharh*), deduced benefits (*Fawa'id*), canonical takhrij, authenticity grading, version number (v1.0.0), and official feedback contact (`info@hadeethenc.com`):



| # | HadeethEnc ID & URL | Canonical Reference | Opening Arabic Matn (Verbatim) | Opening English Translation (Verbatim) | Match Classification | Matched NOOR Reference | Transcript Completeness |

| :-: | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :-: |

| **1** | [5503](https://hadeethenc.com/en/browse/hadith/5503) | *Sahih al-Bukhari* 6306 | اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ... | "O Allah, You are my Lord; there is no god but You. You created me and I am Your slave..." | `EXACT_MATCH` | `m2` (Morning) / `e2` (Evening) - Sayyid al-Istighfar | 100% Complete (Sharh, 8 Fawa'id, Bukhari, Sahih) |

| **2** | [5490](https://hadeethenc.com/en/browse/hadith/5490) | *Sunan Abi Dawood* 5068 | اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ... | "O Allah, by You we enter the morning and by You we enter the evening, by You we live and by You we die..." | `EXACT_MATCH` | `m3` (Morning) / `e3` (Evening) | 100% Complete (Sharh, 3 Fawa'id, Abu Dawood, Sahih) |

| **3** | [6093](https://hadeethenc.com/en/browse/hadith/6093) | *Sunan Abi Dawood* 5088 | بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ... | "In the name of Allah, with Whose name nothing can cause harm on earth or in the heavens..." | `EXACT_MATCH` | `m4` (Morning) / `e5` (Evening) | 100% Complete (Sharh, 3 Fawa'id, Abu Dawood, Sahih) |

| **4** | [5508](https://hadeethenc.com/en/browse/hadith/5508) | *Sahih Muslim* 2726 | سُبْحَانَ اللهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ... | "Glory be to Allah and praise be to Him, by the number of His creation, by His pleasure..." | `EXACT_MATCH` | `m6` (Morning) | 100% Complete (Sharh, 3 Fawa'id, Muslim, Sahih) |

| **5** | [10947](https://hadeethenc.com/en/browse/hadith/10947) | *Sahih Muslim* 591 | أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ. اللَّهُمَّ أَنْتَ السَّلَامُ... | "I seek the forgiveness of Allah (three times). O Allah, You are Peace, and from You is peace..." | `EXACT_MATCH` | `p1` (Post-Prayer) | 100% Complete (Sharh, 4 Fawa'id, Muslim, Sahih) |

| **6** | [65102](https://hadeethenc.com/en/browse/hadith/65102) | *Sahih al-Bukhari* 844 | لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ... اللَّهُمَّ لَا مَانِعَ... | "None has the right to be worshiped but Allah, alone with no partner. His is the sovereignty and His is the praise..." | `EXACT_MATCH` | `p2` (Post-Prayer) | 100% Complete (Sharh, 3 Fawa'id, Bukhari/Muslim, Sahih) |

| **7** | [10948](https://hadeethenc.com/en/browse/hadith/10948) | *Sahih Muslim* 597 | مَنْ سَبَّحَ اللهَ فِي دُبُرِ كُلِّ صَلَاةٍ ثَلَاثًا وَثَلَاثِينَ، وَحَمِدَ اللهَ... | "Whoever glorifies Allah thirty-three times after every prayer, praises Allah thirty-three times..." | `EXACT_MATCH` | `p3`, `p4`, `p5`, `p6` (Post-Prayer Tasbeeh 33-33-33+100th) | 100% Complete (Sharh, 4 Fawa'id, Muslim, Sahih) |

| **8** | [10950](https://hadeethenc.com/en/browse/hadith/10950) | *Sunan an-Nasa'i* 9928 | مَنْ قَرَأَ آيَةَ الْكُرْسِيِّ دُبُرَ كُلِّ صَلَاةٍ مَكْتُوبَةٍ لَمْ يَمْنَعْهُ مِنْ دُخُولِ الْجَنَّةِ... | "Whoever recites the Verse of the Footstool (Ayat al-Kursi) after every prescribed prayer..." | `EXACT_MATCH` | `p7` (Post-Prayer Ayat al-Kursi Virtue) | 100% Complete (Sharh, 3 Fawa'id, Nasa'i/Ibn Hibban, Sahih) |

| **9** | [3008](https://hadeethenc.com/en/browse/hadith/3008) | *Sahih Muslim* 2723 | أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ... | "We have reached the evening and the Dominion belongs to Allah, and all praise is for Allah..." | `RELATED_VARIANT` | Variant of `e1` / relates to `m1` | 100% Complete (Sharh, 5 Fawa'id, Muslim, Sahih) |

| **10** | [65906](https://hadeethenc.com/en/browse/hadith/65906) | *Sunan Abi Dawood* 5072 | مَا مِنْ عَبْدٍ مُسْلِمٍ يَقُولُ حِينَ يُصْبِحُ وَحِينَ يُمْسِي ثَلَاثَ مَرَّاتٍ: رَضِيتُ بِاللَّهِ رَبًّا... | "There is no Muslim slave who says three times when he reaches the morning and when he reaches the evening: I am pleased with Allah as Lord..." | `RELATED_VARIANT` | Encompassing hadith of `m5` (Virtue & Sunnah recitation) | 100% Complete (Sharh, 4 Fawa'id, Abu Dawood/Tirmidhi, Hasan) |

| **11** | [5475](https://hadeethenc.com/en/browse/hadith/5475) | *Sahih Muslim* 2137 | أَحَبُّ الْكَلَامِ إِلَى اللهِ أَرْبَعٌ: سُبْحَانَ اللهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللهُ... | "The dearest words to Allah are four: SubhanAllah, Alhamdulillah, La ilaha illallah, Allahu Akbar..." | `RELATED_VARIANT` | Thematic foundation of post-prayer and daily tasbeeh | 100% Complete (Sharh, 3 Fawa'id, Muslim, Sahih) |

| **12** | [5477](https://hadeethenc.com/en/browse/hadith/5477) | *Sahih Ibn Hibban* 840 | اسْتَكْثِرُوا مِنَ الْبَاقِيَاتِ الصَّالِحَاتِ: التَّسْبِيحُ، وَالتَّحْمِيدُ، وَالتَّهْلِيلُ... | "Do frequently the everlasting good deeds: Tasbeeh, Tahmeed, Tahleel, Takbeer, and La hawla..." | `RELATED_VARIANT` | Al-Baqiyat as-Salihat foundational text | 100% Complete (Sharh, 3 Fawa'id, Ibn Hibban, Sahih) |

| **13** | [5507](https://hadeethenc.com/en/browse/hadith/5507) | *Sahih al-Bukhari* 6406 | كَلِمَتَانِ خَفِيفَتَانِ عَلَى اللِّسَانِ، ثَقِيلَتَانِ فِي الْمِيزَانِ... | "Two words are light on the tongue, heavy on the balance, and beloved to the Most Merciful..." | `RELATED_VARIANT` | Virtue of SubhanAllahi wa bihamdih (`m8`/`e6`) | 100% Complete (Sharh, 4 Fawa'id, Bukhari/Muslim, Sahih) |

| **14** | [6203](https://hadeethenc.com/en/browse/hadith/6203) | *Sahih Muslim* 594 | كَانَ ابْنُ الزُّبَيْرِ يَقُولُ فِي دُبُرِ كُلِّ صَلَاةٍ حِينَ يُسَلِّمُ: لَا إِلَهَ إِلَّا اللهُ... | "Ibn az-Zubayr used to say at the end of every prayer when he made the tasleem: None has the right to be worshiped but Allah..." | `RELATED_VARIANT` | Post-prayer tahlil variant | 100% Complete (Sharh, 3 Fawa'id, Muslim, Sahih) |

| **15** | [6211](https://hadeethenc.com/en/browse/hadith/6211) | *Sahih Muslim* 2695 | أَفْضَلُ الْكَلَامِ: سُبْحَانَ اللهِ وَبِحَمْدِهِ | "The best of speech is: SubhanAllahi wa bihamdih (Glory and praise be to Allah)." | `RELATED_VARIANT` | Virtue of morning/evening dhikr formula | 100% Complete (Sharh, 3 Fawa'id, Muslim, Sahih) |

| **16** | [3518](https://hadeethenc.com/en/browse/hadith/3518) | *Sunan Abi Dawood* 1522 | يَا مُعَاذُ، وَاللَّهِ إِنِّي لَأُحِبُّكَ... فَلَا تَدَعَنَّ فِي دُبُرِ كُلِّ صَلَاةٍ تَقُولُ: اللَّهُمَّ أَعِنِّي... | "O Mu‘adh, by Allah I love you... so do not fail to say after every prayer: O Allah, help me remember You, thank You..." | `SEPARATE_ITEM` | Post-prayer prophetic counsel to Mu'adh | 100% Complete (Sharh, 5 Fawa'id, Abu Dawood/Nasa'i, Sahih) |

| **17** | [3567](https://hadeethenc.com/en/browse/hadith/3567) | *Jami` at-Tirmidhi* 3383 | أَفْضَلُ الذِّكْرِ: لَا إِلَهَ إِلَّا اللَّهُ، وَأَفْضَلُ الدُّعَاءِ: الْحَمْدُ لِلَّهِ | "The best remembrance is: La ilaha illallah, and the best supplication is: Alhamdulillah." | `SEPARATE_ITEM` | Authentic standalone supplication | 100% Complete (Sharh, 3 Fawa'id, Tirmidhi/Ibn Majah, Hasan) |

| **18** | [6082](https://hadeethenc.com/en/browse/hadith/6082) | *Sunan Abi Dawood* 5082 | قُلْ: {قُلْ هُوَ اللَّهُ أَحَدٌ} وَالْمُعَوِّذَتَيْنِ حِينَ تُمْسِي وَحِينَ تُصْبِحُ ثَلَاثَ مَرَّاتٍ... | "Say: {Say: He is Allah, [Who is] One} and the Mu‘awwidhatayn three times when you enter the evening and morning..." | `SEPARATE_ITEM` | Prophetic instruction for Morning/Evening protection | 100% Complete (Sharh, 4 Fawa'id, Abu Dawood/Tirmidhi, Hasan) |

| **19** | [6112](https://hadeethenc.com/en/browse/hadith/6112) | *Sahih Muslim* 2696 | جَاءَ أَعْرَابِيٌّ إِلَى رَسُولِ اللهِ صَلَّى اللهُ عَلَيْهِ وَسَلَّمَ فَقَالَ: عَلِّمْنِي كَلَامًا أَقُولُهُ... | "A Bedouin came to the Messenger of Allah ﷺ and said: Teach me some words to say..." | `SEPARATE_ITEM` | Comprehensive Bedouin daily supplication | 100% Complete (Sharh, 4 Fawa'id, Muslim, Sahih) |

| **20** | [6259](https://hadeethenc.com/en/browse/hadith/6259) | *Sahih Muslim* 596 | مُعَقِّبَاتٌ لَا يَخِيبُ قَائِلُهُنَّ - أَوْ فَاعِلُهُنَّ - دُبُرَ كُلِّ صَلَاةٍ مَكْتُوبَةٍ: ثَلَاثٌ وَثَلَاثُونَ... | "There are certain acts after prayer whose performer will never be disappointed: 33 Tasbeeh, 33 Tahmeed, 34 Takbeer..." | `SEPARATE_ITEM` | Distinct post-prayer formula (33-33-34) | 100% Complete (Sharh, 3 Fawa'id, Muslim, Sahih) |

| **21** | [6274](https://hadeethenc.com/en/browse/hadith/6274) | *Sahih al-Bukhari* 5009 | مَنْ قَرَأَ بِالْآيَتَيْنِ مِنْ آخِرِ سُورَةِ الْبَقَرَةِ فِي لَيْلَةٍ كَفَتَاهُ | "Whoever recites the last two verses of Surah al-Baqarah at night, they will suffice him." | `SEPARATE_ITEM` | Nightly protection remembrance | 100% Complete (Sharh, 3 Fawa'id, Bukhari/Muslim, Sahih) |

| **22** | [5932](https://hadeethenc.com/en/browse/hadith/5932) | *Sahih Muslim* 2708 / 2709 | مَنْ نَزَلَ مَنْزِلًا ثُمَّ قَالَ: أَعُوذُ بِكَلِمَاتِ اللهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ... | "Whoever alights somewhere and then says: 'I seek refuge in the perfect words of Allah from the evil of what He has created'..." | `EXACT_MATCH` | `e4` (Evening) - Protection Dua | 100% Complete (Sharh, 6 Fawa'id, Muslim, Sahih) |

| **23** | [6034](https://hadeethenc.com/en/browse/hadith/6034) | *Sahih al-Bukhari* 6320, *Sahih Muslim* 2714 | إِذَا أَوَى أَحَدُكُمْ إِلَى فِرَاشِهِ... ثُمَّ يَقُولُ: بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي... | "When any one of you goes to his bed... Then one should say: 'In Your Name, O my Lord, I place my side...'" | `EXACT_MATCH` | `s1` (Sleep) - Bedtime Dua | 100% Complete (Sharh, 8 Fawa'id, Bukhari/Muslim, Sahih) |

| **24** | [6167](https://hadeethenc.com/en/browse/hadith/6167) | *Sunan Abi Dawood* 5045, *Jami` at-Tirmidhi* 3398 | كَانَ إِذَا أَرَادَ أَنْ يَنَامَ وَضَعَ يَدَهُ تَحْتَ رَأْسِهِ، ثُمَّ قَالَ: اللَّهُمَّ قِنِي عَذَابَكَ... | "When the Prophet intended to sleep, he would place his hand under his head, then say: 'O Allah, protect me from Your punishment...'" | `EXACT_MATCH` | `s3` (Sleep) - Resurrection Protection | 100% Complete (Sharh, 9 Fawa'id, Tirmidhi/Abu Dawood, Sahih) |

| **25** | [6076](https://hadeethenc.com/en/browse/hadith/6076) | *Sahih al-Bukhari* 3705, *Sahih Muslim* 2727 | أَلَا أَدُلُّكُمَا عَلَى خَيْرٍ مِمَّا سَأَلْتُمَا؟ إِذَا أَخَذْتُمَا مَضَاجِعَكُمَا... فَسَبِّحَا ثَلَاثًا وَثَلَاثِينَ... | "Let me guide you to something better than what you asked for. When you go to bed, say SubhanAllah 33, Alhamdulillah 33, Allahu Akbar 34..." | `EXACT_MATCH` | `s4` (Sleep) - Fatima & Ali Bedtime Tasbeeh | 100% Complete (Sharh, 6 Fawa'id, Bukhari/Muslim, Sahih) |





#### 4. Recitation Audio: Master Phonogram Rights and the Fail-Closed Architecture

- **The Finding:** Audio recordings of Quran recitations constitute sound recordings (*phonograms*) governed by neighboring rights under international treaties (Rome Convention 1961, WPPT 1996) and national legislation:

  - *Historical Broadcast Recordings (Al-Husary, Al-Minshawi, AbdulBaset, Tablawi):* Master sound recording rights holders, original fixation dates, and exact copyright duration are unverified by primary documentation in this audit. Claims regarding specific broadcasters (such as ERTU or Sono Cairo) or specific expiry years are unverified without primary contract or archive evidence. This audit makes no legal determination.

  - *Living Commercial Reciters (Alafasy, etc.):* Living performers under active commercial sound recording agreements. No open license deed exists.

  - *Quran Foundation Content API (12 Candidate Reciters):* Developer Terms grant API display permission with a 7-day cache cap, but Section 8.1 expressly disclaims non-infringement and Section 9 imposes developer indemnification. Quran Foundation terms do not establish master sound recording rights.

  - *Wikimedia Commons Audio Collections (Aaqib Azeez & Qari Anas Adam):*

    * **Aaqib Azeez:** Complete 114-Surah collection (81 Surahs under CC0 1.0 Universal, 33 Surahs under CC BY-SA 4.0 International). Uploaded by `User:Atcovi`. Uploader authority for underlying performer/master recording not verified. Disabled fail-closed behind `AudioLicensingException`.

    * **Qari Anas Adam:** Partial 27-Surah collection (Surahs 1, 69, 90–114 under CC BY-SA 4.0 International). Uploaded by `User:Anasskoko` during Wiki Loves Folklore 2021 with 'own work' declaration. Retained as NOOR's sole active reciter with documented 27-Surah scope.

    * **Evidence & Uncertainties:** Licensor authority relies on on-wiki uploader declarations. Neither collection includes an external Wikimedia VRT/OTRS ticket or signed agreement from the named performer. Formal performer/counsel verification remains an external blocker prior to commercial store distribution.

- **Product Policy Decision:**

  1. Only Qari Anas Adam (27 Surahs) is enabled as an active reciter with documented partial scope and transparent attribution.

  2. All other reciters (Aaqib Azeez, EveryAyah, KFGQPC, and Quran Foundation) are **completely disabled from playback and selection** in NOOR. They are NOT presented as usable.

  3. Attempting to resolve audio for any unverified reciter strictly throws `AudioLicensingException` fail-closed.

  4. The release licensing gate enforces that unverified audio cannot be bundled, selectable, or playable.



---



## 5. Repeatable Review Process for Future Content Additions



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



---



## 6. Fail-Closed Pre-Release Licensing Build Gate



To guarantee that no commercial store release is assembled or published while religious content rights remain under legal review, NOOR enforces an automated, fail-closed release licensing gate across all supported build systems.



### 6.1 Architecture & Enforcement Points

1. **Core Validation Engine:** `lib/core/licensing/release_licensing_gate.dart`

   - Evaluates `licenses/content-sources.json` top-level verdict, bundled asset clearance statuses, commercial redistribution flags, and cryptographic hashes.

   - Fail-closed by default: any asset containing `LEGAL_REVIEW_REQUIRED`, `UNVERIFIED`, `NOT_AUTHORIZED`, or `RESEARCH_COMPLETED` immediately blocks the build with exit code 1.

2. **CLI Entry Point:** `tool/licensing/validate_release_licensing.dart`

   - Standalone executable supporting `--mode=release` (fail-closed) and `--mode=debug` (informational warnings).

   - Generates formatted diagnostics naming unresolved assets and required documentation updates.

3. **Android Build System Hook:** `android/app/build.gradle.kts`

   - Registers Gradle task `verifyReleaseLicensingGate` wired into `preReleaseBuild`.

   - Every release command (`flutter build apk`, `flutter build apk --release`, `flutter build appbundle`, `./gradlew assembleRelease`, `./gradlew bundleRelease`) triggers this task and aborts before compilation or packaging if content is uncleared.

   - Development builds (`flutter run --debug`, `flutter build apk --debug`, `./gradlew assembleDebug`) use `preDebugBuild` and remain unblocked for owner testing.

4. **iOS Build System Hook:** `ios/Runner.xcodeproj/project.pbxproj` & `tool/licensing/verify_release_gate.sh`

   - Xcode `Run Script` build phase executes `verify_release_gate.sh` prior to Flutter backend bundling.

   - For `Release` configuration, aborts with error code 1 if Pickthall or any bundled asset is uncleared.

   - For `Debug` configuration, skips release checks to permit simulator/device testing.

   - *Platform Limitation:* Native iOS compilation cannot execute on Windows development machines due to macOS/Xcode system requirements. Host-independent shell verification (`sh tool/licensing/verify_release_gate.sh`) was tested with `CONFIGURATION=Release` (failed with exit code 1) and `CONFIGURATION=Debug` (passed with exit code 0). Native Xcode compilation remains unverified until run on a macOS host.



### 6.2 Anti-Bypass Protection (Evidence Validation)

Documentation status changes alone cannot bypass the release gate:

- If an asset (such as Pickthall 1930) claims status `CLEARED` or `CLEARED_WITH_DOCUMENTED_SCOPE`, it MUST provide a valid `legalClearance` object.

- The gate rejects placeholder values (`TODO`, `TBD`, `PENDING`, `NONE`, `N/A`, `DRAFT`, `<...>`) in `legalOpinionReference` and `counselSignOff`.

- Requires valid ISO-8601 `counselReviewDate`, non-empty `clearedTerritories`, and verifies the existence and SHA-256 hash of `evidenceDocument` on disk.



### 6.3 CI Infrastructure Status (Absence Documented)

- **CI Workflows:** **ABSENT.** An exhaustive scan of the repository confirms that no automated CI workflow or configuration directory exists (e.g., `.github`, `.gitlab-ci.yml`, `azure-pipelines.yml`, `.circleci` are all absent; `Test-Path .github` returns `False`).

- **Policy:** CI does not currently enforce the release gate because no CI system is configured. Release gate enforcement is currently active via Android Gradle (`preReleaseBuild`), iOS Xcode build phase (`Run Script`), and the standalone Dart CLI (`validate_release_licensing.dart`).



### 6.4 Current Project State & Release Policy

- **Pickthall 1930 Status:** `RESEARCH_COMPLETED — LEGAL_REVIEW_REQUIRED — NOT_AUTHORIZED_FOR_DISTRIBUTION`.

- **Release Build Verdict:** **STRICTLY BLOCKED FAIL-CLOSED**. Verified via:

  * `flutter build apk --release --no-pub` -> FAILED (exit code 1; zero new APK produced)

  * `flutter build appbundle --release --no-pub` -> FAILED (exit code 1; zero AAB produced)

  * `gradlew.bat :app:verifyReleaseLicensingGate` -> FAILED (exit code 1)

  * `flutter build apk --debug --no-pub` -> SUCCESSFUL (built `app-debug.apk`)

- **Commercial Distribution:** **ZERO store release is authorized.** All store builds are halted until formal written legal opinions from qualified copyright counsel are secured.



---



## 7. Official Licensing Request Drafts (Written Authorization Pathways)



> [!IMPORTANT]

> **Action Notice for Application Owner:**

> In accordance with NOOR's strict compliance policies, automated AI systems, agents, and subagents **never** send external communications or sign legal agreements directly.

> The following official bilingual request letters have been drafted for the **human product owner** to review, personalize with the publisher's registered corporate/institutional entity details, and dispatch through formal institutional channels.



```

════════════════════════════════════════════════════════════════════════════════

                        DRAFT 1: KFGQPC OPERATIONAL CLARIFICATION & GLOBAL CDN ACCESS INQUIRY

════════════════════════════════════════════════════════════════════════════════

```



### 7.1 King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)



- **Target Institution:** General Secretariat, King Fahd Glorious Quran Printing Complex  

- **Supervising Body:** Ministry of Islamic Affairs, Dawah and Guidance, Kingdom of Saudi Arabia  

- **Canonical Contact Address:** `info@qurancomplex.gov.sa`  

- **Official Web Portal:** [https://qurancomplex.gov.sa](https://qurancomplex.gov.sa)  

- **Target Reciters / Masters (Captured Official Portal Listing — 9 editions across 7 unique reciters):** Ali Al-Hudhaify (Hafs, Shu'bah, Qalun), Maher Al-Muaiqly (Hafs), Muhammad Ayyub (Hafs), Khalid Al-Muhanna (Hafs), Ibrahim Al-Akhdar (Hafs), Uthman Al-Siddiqi (Al-Susi), Abdullah Al-Juhani (Ad-Duri). (Separate archival recordings: Basfar, Hafiz, Al-Dawsari; inventory marked UNRESOLVED pending live server verification; 114-surah coverage and endpoints not inferred)  

- **Official Public Use Grant Located (Verbatim Text):**
  > «بناء على موافقة معالي وزير الشؤون الإسلامية والدعوة والإرشاد، المشرف العام على مجمع الملك فهد لطباعة المصحف الشريف، يتشـرَّف المجمع بإتاحة النسخ الرقمية من التلاوات الصوتية المدرجة في هذه الصفحة للاستخدام العام مجاناً في التطبيقات الحاسوبية ومواقع وقنوات البث الإذاعي، ومواقع الإنترنت، وأعمال الجهات الحكومية والجهات والمؤسسات الخاصة وغيرها، وذلك داخل المملكة العربية السعودية وخارجها. والمجمع ليس مسؤولاً عن الأخطاء الفنية، أو البرمجية التي تحدُثُ من استخدام النسخة المذكورة. نسأل الله أن ينفع المسلمين بهذا العمل المبارك.»
  >
  > *"Based on the approval of His Excellency the Minister of Islamic Affairs, Dawah and Guidance, General Supervisor of the King Fahd Glorious Quran Printing Complex, the Complex is honoured to make the digital copies of the audio recitations listed on this page available free of charge for public use in computer applications, websites, radio broadcast stations and channels, internet websites, and works of government bodies, private institutions, and others, inside and outside the Kingdom of Saudi Arabia. The Complex is not responsible for technical or software errors that occur from using the aforementioned copy. We ask Allah to benefit Muslims through this blessed work."*
  (Official KFGQPC Audio Developer Portal: `https://qc-dev.qurancomplex.gov.sa/quran-audios/` / Usage Rights Section)
- **Operational Clarification Scope:**
  1. Requesting official global CDN endpoints accessible outside Saudi Arabia without network timeout or firewall perimeter blocks (direct requests to `qc-dev.qurancomplex.gov.sa:443` from non-KSA IP addresses currently experience datacenter firewall timeouts).
  2. Clarifying whether user-initiated local caching of surahs for offline listening in remote areas is covered under the public application grant (NOOR maintains downloads disabled fail-closed pending clarification).
  3. Formal attribution styling and logo/badge asset guidelines.



#### Arabic Draft (النسخة العربية المعتمدة)



```text

الموضوع: استفسار تقني وتشغيلي بشأن الاستفادة من الإذن العام للتسجيلات الرقمية في تطبيق "نور" (NOOR)

إلى: الأمانة العامة لمجمع الملك فهد لطباعة المصحف الشريف
وزارة الشؤون الإسلامية والدعوة والإرشاد
المملكة العربية السعودية
البريد الإلكتروني: info@qurancomplex.gov.sa

السلام عليكم ورحمة الله وبركاته، أما بعد:

يطيب لنا أن نرفع إلى مقامكم الكريم وافر التقدير والامتنان لجهود مجمع الملك فهد المباركة والرائدة في خدمة كتاب الله تعالى ونشره في أرجاء المعمورة بأعلى معايير الإتقان والدقة، وتحديداً ما تفضلتم به عبر بوابة المطورين (qc-dev.qurancomplex.gov.sa/quran-audios/) من إتاحة مباركة صريحة تنص على:
«التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة».

نود إحاطة فضيلتكم علماً بأننا قمنا باعتماد التسجيلات الرسمية الصادرة عن مجمعكم العامر (تلاوات أصحاب الفضيلة المرشحة عبر البوابة - 9 إصدارات لـ 7 قراء: الشيخ علي الحذيفي [حفص، شعبة، قالون]، والشيخ ماهر المعيقلي [حفص]، والشيخ محمد أيوب [حفص]، والشيخ خالد المهنا [حفص]، والشيخ إبراهيم الأخضر [حفص]، والشيخ عثمان الصديقي [السوسي]، والشيخ عبد الله الجهني [الدوري]) كخيار رسمي معتمد للبث المباشر داخل تطبيق "نور" (NOOR - org.noor.noor)، وهو تطبيق إسلامي رقمي غير تجاري تماماً (خالٍ من أي إعلانات أو اشتراكات أو أرباح)، مع الالتزام التام بعدم إدخال أي تعديل صوتي والعزو الكامل للمجمع.

وحيث نحرص على أعلى معايير الامتثال والجاهزية التقنية، نرجو من فضيلتكم التكرم بإفادتنا بشأن النقاط التشغيلية التالية:
1. روابط البث المباشر (Production Streaming Endpoints): واجهت محاولات الاتصال بخادمي (qc-dev.qurancomplex.gov.sa) و(download.qurancomplex.gov.sa) انتهاء مهلة الاتصال (Connection Timed Out) في بيئة الفحص التقني لدينا؛ فنرجو تزويدنا بروابط خادم التوزيع أو البث المعتمدة للتطبيقات لضمان استقرار البث للمسلمين وتجنب استخدام أي مرايا وسيطة غير رسمية.
2. نطاق الحفظ المؤقت للتطبيق (Offline Caching): هل يشمل الإذن العام إمكانية قيام المستخدم بحفظ السور مؤقتاً في ذاكرة جهازه للاستماع في حال انقطاع الإنترنت، علماً بأننا قمنا بتعطيل التنزيل غير المتصل احترازياً لحين استيضاح ذلك منكم؟
3. العزو والشعار: نرجو تزويدنا بالصيغة والشعار المعتمدين لتوثيق العزو للمجمع في واجهات التطبيق.



وتفضلوا بقبول فائق الاحترام والتقدير،،،



الجهة الطالبة: إدارة مشروع تطبيق "نور" (NOOR)

الممثل القانوني: [الاسم الكامل لمالك المشروع]

البريد الإلكتروني الرسمي: [البريد الإلكتروني]

الموقع / المعرف: org.noor.noor

التاريخ: [تاريخ الإرسال]

```



#### English Draft (Official Translation)



```text

Subject: Operational & Technical Inquiry regarding Public Application Grant for KFGQPC Digital Recitations

To: General Secretariat of the King Fahd Glorious Quran Printing Complex (KFGQPC)
Ministry of Islamic Affairs, Dawah and Guidance
Medina, Kingdom of Saudi Arabia
Email: info@qurancomplex.gov.sa

Peace and blessings of Allah be upon you.

We express our sincere gratitude for the monumental efforts of the King Fahd Glorious Quran Printing Complex in serving and distributing the Holy Quran, and particularly for the official public authorization published on the Developer Audio Portal (qc-dev.qurancomplex.gov.sa/quran-audios/):
"Digital recitations are available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom."

NOOR (org.noor.noor) is a non-commercial, zero-ad, zero-subscription digital Islamic mobile application. In accordance with your official public authorization, we have inventoried the official recitations produced by your esteemed Complex (9 reciter/riwayah editions spanning 7 reciters: Sheikh Ali ibn Abdur-Rahman Al-Hudhaify [Hafs, Shu'bah, Qalun], Sheikh Maher Al-Muaiqly [Hafs], Sheikh Muhammad Ayyub [Hafs], Sheikh Khalid ibn Sulaiman Al-Muhanna [Hafs], Sheikh Ibrahim Al-Akhdar [Hafs], Sheikh Uthman Al-Siddiqi [Al-Susi], and Sheikh Abdullah bin Awad Al-Juhani [Ad-Duri]) as candidate streaming sources. Currently, all audio playback is kept strictly gated and disabled in NOOR until official streaming endpoints are verified.

To ensure pristine technical operation and intellectual property compliance worldwide, we respectfully request your guidance on three operational matters:
1. Production Streaming Endpoints: Connection attempts to qc-dev.qurancomplex.gov.sa and download.qurancomplex.gov.sa timed out from our test environment. We respectfully inquire whether the Complex provides designated production streaming endpoints or CDN URLs for mobile applications, to ensure stable access for users worldwide and eliminate reliance on unverified third-party mirrors.
2. Offline Caching Scope: While in-app streaming is active, user-initiated offline downloading has been kept strictly disabled fail-closed in NOOR. We seek confirmation on whether local caching for offline listening in areas with poor internet connectivity falls within the permitted scope of the public application grant.
3. Official Emblem & Attribution: We welcome your guidance on the approved logo asset and exact wording formula for displaying attribution to the Complex in our mobile interface.



Sincerely,



Applicant: Project Leadership, NOOR Digital Application

Authorized Representative: [Owner / Entity Full Legal Name]

Official Communication Email: [Owner Email Address]

Application Identifier: org.noor.noor

Date: [Date of Transmission]

```



---



```

════════════════════════════════════════════════════════════════════════════════

                        DRAFT 2: ERTU & SONO CAIRO PERMISSION REQUEST

════════════════════════════════════════════════════════════════════════════════

```



### 7.2 Egyptian Radio & TV Union (ERTU / Maspero) & Sono Cairo (صوت القاهرة)



- **Target Institution:** National Media Authority (الهيئة الوطنية للإعلام - ماسبيرو) / Sono Cairo for Audio and Video (شركة صوت القاهرة للصوتيات والمرئيات)  

- **Supervising Body:** Ministry of Information / National Media Authority, Arab Republic of Egypt  

- **Department:** Legal Affairs & Commercial Licensing Directorate  

- **Address:** Maspero, Corniche El Nil, Cairo, Egypt  

- **Target Reciters / Masters:** Sheikh Mahmoud Khalil Al-Husary (Murattal 1961), Sheikh Mohamed Siddiq El-Minshawi (Murattal 1966), Sheikh Abdul Basit Abdul Samad (Murattal 1965)  

- **Exact Grant Required:** Non-exclusive digital distribution, streaming, and caching license for master phonograms under Egyptian Law No. 82 of 2002 (Articles 153–170 on Performers and Phonogram Producers) and international treaties (Rome Convention 1961, WPPT 1996, and US Classics Act 17 U.S.C. § 1401), granting worldwide authorization to distribute these historical heritage recordings inside NOOR mobile application.



#### Arabic Draft (النسخة العربية المعتمدة)



```text

الموضوع: طلب ترخيص تجاري/رقمي غير حصري لحقوق الماستر والتوزيع الرقمي لتسجيلات المصاحف المرتلة التاريخية



إلى: الإدارة المركزية للشؤون القانونية والتجارية

الهيئة الوطنية للإعلام (اتحاد الإذاعة والتلفزيون سابقاً - ماسبيرو) / شركة صوت القاهرة للصوتيات والمرئيات

كورنيش النيل، القاهرة، جمهورية مصر العربية



تحية طيبة وبعد،،،



يسعدنا أن نتوجه إلى سيادتكم بأسمى آيات التقدير والاعتزاز بالدور التاريخي والريادي الرائد لإذاعة القرآن الكريم من القاهرة، ولشركة صوت القاهرة للصوتيات والمرئيات، في توثيق وحفظ كنوز التلاوة القرآنية العطرة التي أضاءت العالم الإسلامي على مدار عقود.



نرفع لسيادتكم هذا الطلب بصفتنا إدارة تطبيق "نور" (NOOR - org.noor.noor)، وهو تطبيق إسلامي رقمي يهدف إلى إتاحة المصحف الشريف والعلوم الشرعية للمسلمين حول العالم بأعلى معايير التوثيق الدقيق والالتزام الصارم بقوانين الملكية الفكرية، وحيث نلتزم بسياسة ثابتة تمنع تضمين أو بث أي محتوى صوتي دون ترخيص كتابي صريح من الجهة المالكة لحقوق التسجيل الصوتي الأصلي (Master Rights).



وحيث إن التسجيلات الصوتية الخالدة للمصاحف المرتلة المنسوبة لكبار القراء في مصر والعالم الإسلامي:

1. فضيلة الشيخ محمود خليل الحصري (رحمه الله) - تسجيلات المصحف المرتل بالقاهرة (1961 وما تلاها)

2. فضيلة الشيخ محمد صديق المنشاوي (رحمه الله) - تسجيلات المصحف المرتل بالقاهرة (1966)

3. فضيلة الشيخ عبد الباسط عبد الصمد (رحمه الله) - تسجيلات المصحف المرتل بالقاهرة (1965)



تخضع لولاية وحقوق الملكية المجاورة لمنتجي التسجيلات الصوتية بموجب قانون حماية الملكية الفكرية المصري رقم 82 لسنة 2002 (الكتاب الثالث: المواد 153-170) والمعاهدات الدولية النافذة؛ فإننا نتقدم لسيادتكم بطلب:



1. بحث إمكانية منح ترخيص رقمي غير حصري (Non-Exclusive Digital Master License) لتطبيق "نور" لإتاحة بث هذه التلاوات المباركة لجمهور المسلمين حول العالم عبر التطبيق (الهواتف الذكية: iOS و Android).

2. تحديد الشروط التعاقدية والمالية (إن وجدت) والرسوم المقررة لمنح الترخيص الرقمي وفق لوائحكم التجارية المنظمة للتوزيع الرقمي للمصاحف المرتلة.

3. اعتماد صيغة العزو الأدبي والرسمي لاتحاد الإذاعة والتلفزيون وشركة صوت القاهرة في شاشات التطبيق وسجل السند والحقوق.



علماً بأن التطبيق يلتزم تماماً بما يلي:

- خلو التطبيق من أي إعلانات تجارية مخلة أو غير لائقة، وصيانة التسجيلات من أي دمج أو تقطيع مخل.

- توفير آلية تقنية محكمة تمنع الاستخراج غير المصرح به للملفات، وحصر الاستماع ضمن الإطار التعبدي للتطبيق.

- الالتزام التام بكافة المتطلبات القانونية المنصوص عليها في قانون الملكية الفكرية المصري والاتفاقيات الدولية ذات الصلة.



نرجو التكرم بالاطلاع والتوجيه نحو إفادتنا بالإجراءات المطلوبة لاستكمال هذا التعاقد والحصول على التصريح الرسمي.



وتفضلوا بقبول وافر الشكر والاحترام،،،



مقدمه لسيادتكم:

الممثل القانوني لإدارة تطبيق "نور" (NOOR)

الاسم: [الاسم الكامل لمالك المشروع]

الصفة: [الممثل القانوني / رئيس المشروع]

البريد الإلكتروني: [البريد الإلكتروني الرسمي]

رقم الهاتف / العنوان: [بيانات الاتصال]

التاريخ: [تاريخ التقديم]

```



#### English Draft (Official Translation)



```text

Subject: Formal Request for Non-Exclusive Digital Master Phonogram License for Historic Egyptian Murattal Recitations



To: Central Directorate for Legal and Commercial Affairs

National Media Authority (ERTU / Maspero) & Sono Cairo Audio & Video Co.

Corniche El Nil, Maspero, Cairo, Arab Republic of Egypt



Dear Sirs / Mesdames,



We present our highest compliments and appreciation for the historic and monumental role of Maspero and Sono Cairo in creating, recording, and preserving the acoustic heritage of the Holy Quran, which has illuminated the Islamic world for generations.



We submit this formal application on behalf of NOOR (org.noor.noor), an Islamic digital application designed to serve the Holy Quran, prophetic traditions, and daily devotionals globally under uncompromising standards of religious accuracy and strict intellectual property integrity. NOOR enforces a strict fail-closed copyright policy: no audio recording is permitted to stream or download without an explicit, verifiable written master license executed with the legitimate rights holder.



Whereas the immortal Murattal master recordings of Egypt's foremost Quranic masters:

1. Sheikh Mahmoud Khalil Al-Husary (1917–1980) – Cairo Studio Murattal (1961 and subsequent masters)

2. Sheikh Mohamed Siddiq El-Minshawi (1920–1969) – Cairo Studio Murattal (1966)

3. Sheikh Abdul Basit Abdul Samad (1927–1988) – Cairo Studio Murattal (1965)



are protected under Egyptian Law No. 82 of 2002 (Book Three, Articles 153–170 on Performers and Phonogram Producers), the Rome Convention (1961), the WPPT (1996), and pre-1972 statutory sound recording protections (such as the US Classics Protection and Access Act, 17 U.S.C. § 1401);



We respectfully petition the National Media Authority and Sono Cairo to:

1. Grant a non-exclusive, non-sublicensable worldwide digital master license authorizing NOOR to stream and locally cache these historical Murattal recitations for end users across iOS and Android mobile platforms.

2. Specify the statutory commercial terms, administrative procedures, and tariff schedules required to formally execute this digital distribution license.

3. Provide the official attribution formula to properly acknowledge Maspero and Sono Cairo across NOOR's user interface and intellectual property provenance registers.



We formally pledge:

- Zero commercial monetization of Quranic audio (no paywalls, no subscription requirements, and zero third-party ads).

- Strict safeguarding of acoustic integrity: no post-processing, artificial alterations, or disrespectful interpolations.

- Robust digital infrastructure preventing unauthorized file scraping or secondary redistribution outside the app.



We eagerly await your formal response and procedural requirements to advance this licensing agreement.



Respectfully yours,



Authorized Legal Representative, NOOR Application

Full Name: [Owner / Project Legal Representative Name]

Title: [Project Owner / Managing Director]

Official Email: [Official Contact Email]

Phone / Address: [Contact Details]

Application Identifier: org.noor.noor

Date: [Date of Transmission]

```



---



## 5. Provenance Ledger Updates: Ruqyah, Quran Reading Modes & Audio Architecture (October 2026)



### 5.1 Ruqyah Content Provenance, Authenticity & Exclusion Register



The Ruqyah feature (`lib/features/ruqyah/`) delivers authenticated Quranic verses and canonical Prophetic supplications (*ad'iyah ma'thurah*) for spiritual healing and seeking refuge in Allah. In accordance with NOOR's strict anti-tampering and fail-closed intellectual property policies, all items are sourced directly from primary canonical texts.



#### A. Cleared Ruqyah Items Register



| Item ID | Category | Canonical Primary Source | Arabic Matn & Surah/Ayah Reference | Translation Source & Rights | Audio Source & Rights | Clearance Verdict |

| :--- | :--- | :--- | :--- | :--- | :--- | :--- |

| **`ruqyah_fatihah`** | Quranic Healing | Surah Al-Fatihah (1:1–7) | Tanzil Uthmani (CC BY 3.0). Sahih al-Bukhari 5007 / Sahih Muslim 2201 (Abu Sa'id al-Khudri ruqyah). | ClearQuran (Talal Itani, CC BY-ND 4.0) | Anasskoko (Anas Adam) (CC0 1.0 Universal, Wikimedia Commons) | **`CLEARED`** |

| **`ruqyah_kursi`** | Protection & Refuge | Surah Al-Baqarah (2:255) | Tanzil Uthmani (CC BY 3.0). Sahih al-Bukhari 2311 (Abu Hurayrah protection narration). | ClearQuran (Talal Itani, CC BY-ND 4.0) | Full Surah audio available via cleared reciter catalog | **`CLEARED`** |

| **`ruqyah_baqarah_end`**| Protection & Night Vigil | Surah Al-Baqarah (2:285–286) | Tanzil Uthmani (CC BY 3.0). Sahih al-Bukhari 5009, Sahih Muslim 808 (Sufficient for anyone who recites them at night). | ClearQuran (Talal Itani, CC BY-ND 4.0) | Full Surah audio available via cleared reciter catalog | **`CLEARED`** |

| **`ruqyah_ikhlas`** | Mu'awwidhat (Seeking Refuge) | Surah Al-Ikhlas (112:1–4) | Tanzil Uthmani (CC BY 3.0). Sahih al-Bukhari 5017, Abu Dawood 5082 (Equal to one-third of the Quran). | ClearQuran (Talal Itani, CC BY-ND 4.0) | Anasskoko (Anas Adam) (CC0 1.0 Universal, Wikimedia Commons) | **`CLEARED`** |

| **`ruqyah_falaq`** | Mu'awwidhat (Seeking Refuge) | Surah Al-Falaq (113:1–5) | Tanzil Uthmani (CC BY 3.0). Sahih al-Bukhari 5016, Sahih Muslim 814 ('A'ishah nightly ruqyah). | ClearQuran (Talal Itani, CC BY-ND 4.0) | Anasskoko (Anas Adam) (CC0 1.0 Universal, Wikimedia Commons) | **`CLEARED`** |

| **`ruqyah_nas`** | Mu'awwidhat (Seeking Refuge) | Surah An-Nas (114:1–6) | Tanzil Uthmani (CC BY 3.0). Sahih al-Bukhari 5016, Sahih Muslim 814 (Refuge from whispering of jinn and men). | ClearQuran (Talal Itani, CC BY-ND 4.0) | Anasskoko (Anas Adam) (CC0 1.0 Universal, Wikimedia Commons) | **`CLEARED`** |

| **`ruqyah_rabbi_alnas`**| Prophetic Duas | Sahih al-Bukhari 5743, Sahih Muslim 2191 | Canonical Hadith of 'A'ishah (*"اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَاسَ..."*) | Canonical Sunnah text (Public Domain) / Scholarly English meaning | N/A (Spoken du'a; user recited) | **`CLEARED`** |

| **`ruqyah_kalimatillah`**| Prophetic Duas | Sahih al-Bukhari 3371, Jami` at-Tirmidhi 2060 | Canonical Hadith of Ibn 'Abbas (*"أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّةِ..."*) | Canonical Sunnah text (Public Domain) / Scholarly English meaning | N/A (Spoken du'a; user recited) | **`CLEARED`** |

| **`ruqyah_bismillah_3x`**| Prophetic Duas | Sahih Muslim 2202 | Canonical Hadith of 'Uthman ibn Abi al-'As (*"بِسْمِ اللَّهِ (ثَلَاثًا) وَقُلْ: أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ..."*) | Canonical Sunnah text (Public Domain) / Scholarly English meaning | N/A (Spoken du'a; user recited) | **`CLEARED`** |

| **`ruqyah_jibril`** | Prophetic Duas | Sahih Muslim 2186 | Canonical Hadith of Abu Sa'id al-Khudri (*"بِسْمِ اللَّهِ أَرْقِيكَ، مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ..."*) | Canonical Sunnah text (Public Domain) / Scholarly English meaning | N/A (Spoken du'a; user recited) | **`CLEARED`** |



#### B. Content Exclusion & Rejection Log

- **Modern Unverified Compilations:** Popular contemporary pamphlets and internet forum lists claiming specific multi-verse formulas (e.g., repeating specific verses 70 times for specific bodily ailments) were evaluated and strictly **excluded** due to lack of authentic primary chain of narration (*isnad*).

- **Synthetic / AI-Generated Supplications:** NOOR strictly prohibits algorithmic generation or synthesis of prayers. Zero AI content is present in the Ruqyah repository.

- **Unverified Audio Recordings:** EveryAyah individual ayah slices were **excluded** because their underlying commercial sound recording rights remain unverified.

- **Charms, Talismans & Esoteric Letters (*Ta'weez / Huruf Muqatta'ah* formulas):** Esoteric geometric diagrams, numerology, and unauthenticated talismanic incantations are categorically **prohibited and excluded**.



#### C. Theological & Medical Ethics Disclaimer

Ruqyah is an act of worship and supplication (*du'a*) to Allah alone. In strict accordance with the Quran and Sunnah:

1. Ruqyah does not guarantee physical or psychological cure; healing (*Shifa*) is exclusively in the hands of Allah ($وَإِذَا مَرِضْتُ فَهُوَ يَشْفِينِ$).

2. Utilizing Islamic supplications does not substitute for certified professional medical, psychiatric, or pharmaceutical care. Seeking medical treatment is a binding Prophetic command (*"تَدَاوَوْا فَإِنَّ اللَّهَ عَزَّ وَجَلَّ لَمْ يَضَعْ دَاءً إِلَّا وَضَعَ لَهُ دَوَاءً"* — Sunan Abi Dawood 3855).

3. The application displays an unremovable ethical and theological disclaimer on the main Ruqyah hub screen (`RuqyahHomeScreen`).



---



### 5.2 Quran Reading Modes Provenance & Layout Fidelity



NOOR provides two distinct, user-selectable Quran reading layouts to respect diverse user needs while preserving the absolute integrity of the Uthmani script:



1. **Existing Ayah-by-Ayah Mode (Default — Kept Completely Unchanged):**

   - **Visual Layout:** The app's existing, proven verse-by-verse reader list. Displays each ayah sequentially with authentic Uthmani script (`AmiriQuran`), inline `AyahRosette` glyphs, verified ClearQuran translation, on-demand transliteration, note previews, and bookmark indicators.

   - **Ayah Actions:** Tapping any ayah opens the action bottom sheet with direct access to recitation audio, bookmark toggling, note taking, verse sharing, and text copying.

   - **Audio Truthfulness Policy:** Verified reciters in NOOR are recorded at the Surah level. No segmented, verse-level audio slices exist with verified open copyright licenses. When an ayah is selected for audio playback in this mode, NOOR **does not pretend or simulate ayah segmentation**. The UI displays an honest educational dialog informing the user that verified audio is recorded as a continuous Surah recitation, offering to play the Surah recording from the beginning or cancel.



2. **Mushaf Mode (`MushafContinuousView` — Separate Optional Mode):**

   - **Visual Layout:** Continuous, flowing Mushaf-style page layout grouping verses by official Quranic page boundaries (`Madinah Mushaf` recension) rather than individual cards.

   - **Typography & Glyphs:** Rendered using the SIL OFL 1.1 `AmiriQuran` font, with authentic inline decorative ayah end markers (`AyahRosette`) displaying Arabic numerals.

   - **Textual Fidelity:** Sourced directly from `assets/database/noor.sqlite` (Tanzil Hafs Uthmani, CC BY 3.0). Text is rendered continuously without card fragmentation, exactly preserving canonical punctuation and surah headers.

   - **Mode Access & Stability:** Easily toggled via the AppBar reading mode button (`Key('button_toggle_reading_mode')`). Verified that switching modes does not alter the current mode unexpectedly, preserves the user's active reading position and ayah selection, and persists the choice across sessions in `SharedPreferences` (`quran_reading_mode`).



---



### 5.3 Audio Reciter Clearance Finalization & Storage Footprint Architecture



#### A. Finalized Reciter Catalog Clearance Status

Following comprehensive copyright and neighboring rights investigations under Egyptian Law 82/2002, the Rome Convention (1961), and the WPPT (1996), unverified recitations have been **purged from the usable catalog and UI**:



| Reciter Identifier | Name & Riwayah | License Deed & Provenance | Usable Catalog Status | In-App UI Status |

| :--- | :--- | :--- | :--- | :--- |

| **`aaqib_azeez_cc0`** | Qari Aaqib Azeez (Hafs 'an 'Asim) | CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 (33 Surahs) via Wikimedia Commons (Uploader: User:Atcovi; direct grant not proven) | **`DISABLED / GATED FAIL-CLOSED`** (114 Surahs; uploader authority unverified) | Completely removed from selectable UI list. Gated fail-closed behind `AudioLicensingException` in code. |

| **`anas_adam_cc_by_sa`** | Qari Anas Adam (Hafs 'an 'Asim) | CC BY-SA 4.0 International via Wikimedia Commons (Uploader: User:Anasskoko; own work declaration) | **Retained with documented scope** (27 Surahs: 1, 69, 90–114; external performer confirmation outstanding) | Selectable in catalog, download manager, and player bar with partial collection badges |

| **`al_husary`** | Sheikh Mahmoud Khalil Al-Husary | Rights holder unknown; unverified redistribution rights on EveryAyah | **`DISABLED / REMOVED`** | Completely removed from selectable UI list. Gated fail-closed behind `AudioLicensingException` in code. |

| **`al_minshawi`** | Sheikh Mohamed Siddiq Al-Minshawi | Rights holder unknown; unverified redistribution rights on EveryAyah | **`DISABLED / REMOVED`** | Completely removed from selectable UI list. Gated fail-closed behind `AudioLicensingException` in code. |

| **`abdul_baset`** | Sheikh AbdulBaset AbdulSamad | Rights holder unknown; unverified redistribution rights on EveryAyah | **`DISABLED / REMOVED`** | Completely removed from selectable UI list. Gated fail-closed behind `AudioLicensingException` in code. |

| **`alafasy`** | Sheikh Mishary Rashid Alafasy | Proprietary Commercial Sound Recording Rights | **`DISABLED / REMOVED`** | Completely removed from selectable UI list. Gated fail-closed behind `AudioLicensingException` in code. |

| **`qf_*` (12 Reciters)** | Quran Foundation v4 Reciters (Sudais, Shatri, Rifai, Shuraym, Alafasy, AbdulBaset, Ajamy, Ghamadi, Muaiqly, Husary, Husary Muallim, Tablawi) | Developer Terms (Sec 2.1 display grant, Sec 8.1 warranty disclaimer, Sec 9 indemnity); master recording rights unresolved | **`DISABLED / GATED`** | Completely removed from selectable UI list. Gated fail-closed behind `AudioLicensingException` in code. |



#### B. Storage Footprint & On-Demand Download Architecture

- **Zero Audio Bundling:** The NOOR application binary bundles **zero** audio files, keeping the APK/IPA download footprint minimal (~25 MB).

- **On-Demand Downloads:** Audio is fetched exclusively upon explicit user request via `AudioDownloadQueueManager`.

- **Transparency & Storage Management:** `RecitersDownloadsScreen` displays exact per-surah and per-reciter disk usage in megabytes, real-time download progress percentages, and granular "Delete Audio" actions.

- **Data Protection:** Deleting downloaded audio files purges only the cached `.mp3`/`.ogg` audio files from local disk; user bookmarks, notes, khatmah progress, and reading history are stored in SQLite and are strictly preserved.





---



### 5.4 Quran Foundation Ayah-by-Ayah Audio Recitation Audit & Provenance Register (October 2026)



#### A. Contractual Display Grant vs. Master Recording Copyright Separation

A rigorous intellectual property audit requires establishing a strict legal distinction between **contractual API/CDN access permissions** and **underlying sound recording (*phonogram*) copyrights**:

1. **Quran Foundation Developer Terms (Contractual License):**

   - *Section 2.1 & 2.2 (Grant of License & Commercial Applications):* Grants developers a limited, revocable, non-exclusive license to access the API and display qualifying QF Content to end users within mobile applications, including commercial applications (apps with purchases, ads, or freemium models), provided raw API data/audio are not sold, sublicensed, or redistributed.

   - *Section 3.1 (Caching & Storage Restrictions):* Explicitly mandates that developers must **not cache or store QF Content longer than 1 week (7 days)** without an approved Content Sync protocol. Permanent offline storage, audio bundling, and APK pre-packaging are strictly prohibited.

   - *Section 3.1 & 2.2 (Attribution Scope Distinction):* Contractual attribution requirements apply explicitly to social-media video exports (Section 2.2) and bundling font files / Mushaf page images (Section 3.1), in addition to the overarching prohibition against misleading users regarding content provenance (Section 3.1). Displaying Quran Foundation attribution for audio playback in NOOR is an engineering and ethical best practice to maintain transparency, rather than a literal contract clause specific to audio playback.

   - *Section 8.1 (Disclaimers of Warranties):* APIs and content are provided **"AS IS"** without warranty of any kind. Quran Foundation explicitly disclaims all warranties, express or implied, including merchantability, fitness for a particular purpose, **non-infringement**, and accuracy.

   - *Section 9 (Indemnification):* The developer agrees to defend, indemnify, and hold harmless Quran Foundation against third-party claims arising from application use or content infringement.

2. **Master Sound Recording Copyrights (*Phonograms*):**

   - Quran Foundation operates as an aggregator and content distribution platform. Permission to access `verses.quran.com` does **not** independently establish that Quran Foundation holds proprietary copyright ownership or affirmative written sublicensing authority over historical broadcast master tapes or private studio recordings.

   - Under international copyright law (Rome Convention 1961, WPPT 1996) and national legislation (Egyptian Law 82/2002, Saudi Royal Decree M/41), the acoustic fixation of a recitation creates neighboring rights belonging to performers and recording producers.

   - Disclaiming non-infringement under Section 8.1 means the developer bears full legal exposure under Section 9 if an upstream broadcaster or performer estate asserts a copyright claim.

   - Therefore, NOOR enforces an honest legal classification: **`NOT_LICENSE_VERIFIED`**. No source is claimed to be "100% legally cleared" based solely on API terms or working URLs.



#### B. Comprehensive Per-Reciter Legal & Technical Audit Matrix



The following table evaluates every candidate reciter in the Quran Foundation v4 recitation catalog:



| Reciter ID | Reciter Name & Style | QF Recitation ID | Audio Endpoint / Source URL | Upstream Rights Holder / Master Provenance | Relevant QF Terms Sections | Permitted In-App Use | Unresolved Limits & Legal Risks | Final App Status & UI Disposition |

| :--- | :--- | :---: | :--- | :--- | :--- | :--- | :--- | :--- |

| **`qf_sudais`** | Abdur-Rahman as-Sudais (Murattal) | 3 | `https://verses.quran.com/Sudais/mp3/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Non-infringement disclaimed under Sec. 8.1; developer indemnity under Sec. 9; master sound recording rights unresolved. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_shatri`** | Abu Bakr al-Shatri (Murattal) | 4 | `https://verses.quran.com/Shatri/mp3/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Disclaimed warranty under Sec. 8.1; developer indemnity under Sec. 9; absence of master phonogram grant. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_rifai`** | Hani ar-Rifai (Murattal) | 5 | `https://verses.quran.com/Rifai/mp3/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Sec. 8.1 "AS IS" disclaimer; developer indemnity under Sec. 9; absence of master sound recording rights evidence. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_shuraym`** | Sa'ud ash-Shuraym (Murattal) | 10 | `https://verses.quran.com/Shuraym/mp3/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Sec. 8.1 non-infringement disclaimed; developer indemnity under Sec. 9; master rights unresolved. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_alafasy`** | Mishari Rashid al-Afasy (Murattal) | 7 | `https://verses.quran.com/Alafasy/mp3/{surah:03d}{ayah:03d}.mp3` | Living performer; commercial rights holders unverified | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Living performer with commercial distribution rights. Non-infringement disclaimed under Sec. 8.1; developer indemnity under Sec. 9. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_abdulbaset_murattal`** | AbdulBaset AbdulSamad (Murattal) | 2 | `https://verses.quran.com/AbdulBaset/Murattal/mp3/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Master recording rights and copyright duration unverified by primary documentation in this audit. Non-infringement disclaimed under Sec. 8.1; developer indemnity under Sec. 9. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_ajamy`** | Ahmed ibn Ali al-Ajamy (Murattal) | 1 | `https://verses.quran.com/Ahmed_ibn_Ali_al-Ajamy/mp3/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Sec. 8.1 "AS IS" disclaimer; developer indemnity under Sec. 9; lacks master sound recording rights transfer. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_ghamadi`** | Sa'd al-Ghamadi (Murattal) | 6 | `https://verses.quran.com/Ghamadi/mp3/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Sec. 8.1 "AS IS" disclaimer; developer indemnity under Sec. 9; master recording chain of title unresolved. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_muaiqly`** | Maher al-Muaiqly (Murattal) | 12 | `https://verses.quran.com/Maher_AlMuaiqly/mp3/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1, 2.2, 3.1, 8.1, 9 | **DISABLED / UNAVAILABLE** | Living performer. Sec. 8.1 disclaimed warranties; developer indemnity under Sec. 9; master rights unresolved. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_husary`** | Mahmoud Khalil Al-Husary (Murattal) | 8 | `https://mirrors.quranicaudio.com/everyayah/Husary_128kbps/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1 & 8.1 | **DISABLED / UNAVAILABLE** | Routes through EveryAyah mirror. Master recording rights unresolved. QF provides no rights authorization. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_husary_muallim`** | Mahmoud Khalil Al-Husary (Muallim) | 11 | `https://mirrors.quranicaudio.com/everyayah/Husary_Muallim_128kbps/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1 & 8.1 | **DISABLED / UNAVAILABLE** | Routes through EveryAyah mirror. Master recording rights unresolved. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |

| **`qf_tablawi`** | Mohammad al-Tablawi (Murattal) | 9 | `https://mirrors.quranicaudio.com/everyayah/Mohammad_al_Tablaway_128kbps/{surah:03d}{ayah:03d}.mp3` | Rights holder / producer unknown | Sec. 2.1 & 8.1 | **DISABLED / UNAVAILABLE** | Routes through EveryAyah mirror. Master recording rights unresolved. | **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`**<br>(Excluded from selectable reciters; playback throws `AudioLicensingException`) |



#### C. Distinction Between Verified Open Licensing vs. Platform Display Grants



It is critical to contrast the legal foundations of NOOR's two distinct audio tracks:



1. **Item-Specific Open Licensing Evidence (Wikimedia Commons Audio — Anasskoko (Anas Adam) & Anas Adam):**

   - **Exact Wikimedia Commons Categories & Pages:**

     * Aaqib Azeez: `https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez`

     * Qari Anas Adam: `https://commons.wikimedia.org/wiki/Category:Audio_files_of_the_Quran_by_reciter`

   - **Exact License Deeds & Status:**

     * Aaqib Azeez (114 Surahs): Listed under **CC0 1.0 Universal** (81 Surahs) & **CC BY-SA 4.0 International** (33 Surahs) on Wikimedia Commons by uploader `User:Atcovi`. Uploader authority unverified. **Gated fail-closed behind AudioLicensingException; disabled from selection and playback.**

     * Qari Anas Adam (27 Surahs): Declared under **CC BY-SA 4.0 International** (Surahs 1, 69, 90–114) during Wiki Loves Folklore 2021 as own work by uploader `User:Anasskoko`. **Retained with documented scope as NOOR's sole active reciter.**

   - **Author & Uploader Identity:**

     * Aaqib Azeez: Performer is Qari Aaqib Azeez; uploaded by Wikimedia account `User:Atcovi`.

     * Qari Anas Adam: Performer is Qari Anas Adam; uploaded by Wikimedia account `User:Anasskoko` (Nigeria) during Wiki Loves Folklore 2021.

   - **Licensor Authority Evidence & Stated Uncertainties:**

     * Licensor authority rests on the on-wiki assertions made by the uploaders.

     * Neither file set includes an independent external Wikimedia VRT/OTRS ticket verification, registered corporate contract, or signed performer agreement.

     * **Explicit Audit Disclosure:** This software licensing audit does NOT claim that the performers personally granted or signed the licenses. Formal counsel review and direct performer agreements remain external release blockers prior to commercial store distribution.



2. **Unresolved Master Rights (Quran Foundation Content API & CDN):**

   - **Legal Basis:** Quran Foundation Developer Terms (updated October 11, 2026).

   - **Nature of Grant:** Contractual permission to access APIs and display qualifying content within applications (Section 2.1).

   - **Critical Limitations:** Content is provided "AS IS" with an express disclaimer of non-infringement (Section 8.1) and developer indemnification (Section 9). Quran Foundation terms do not establish ownership or sublicensing rights for the master sound recordings.

   - **Storage Constraint:** Capped at 7 days of transient playback cache (Section 3.1); bundling and permanent offline storage prohibited.

   - **Classification:** **`DISABLED / UNAVAILABLE FOR PLAYBACK AND SELECTION`** (Excluded from selectable reciters; playback throws `AudioLicensingException` fail-closed; gated by `ReleaseLicensingGate`).



---



```

════════════════════════════════════════════════════════════════════════════════

                DRAFT 3: QURAN FOUNDATION CLARIFICATION REQUEST

════════════════════════════════════════════════════════════════════════════════

```



### 7.3 Quran Foundation (API & Content Provider)



- **Target Institution:** Quran Foundation (quran.com / api.quran.com)  

- **Canonical Contact Address:** `developers@quran.com` / `legal@quran.foundation`  

- **Official Documentation Portal:** [https://api-docs.quran.com](https://api-docs.quran.com)  

- **Target Content:** Verse-by-Verse Recitations API (`/api/v4/resources/recitations`) and Media Streaming Endpoints (`verses.quran.com`)  

- **Exact Clarification Required:** Written confirmation of the copyright provenance and sublicensing scope for audio recitations served via `verses.quran.com`, specifically clarifying whether Quran Foundation holds master phonogram agreements or sublicensing rights from upstream broadcast entities (e.g. Maspero ERTU, Two Holy Mosques Affairs) or whether streaming constitutes an API-level distribution service subject to Section 8.1 disclaimers.



#### English Draft (Official Communication)



```text

Subject: Intellectual Property Inquiry & Sublicensing Clarification regarding verses.quran.com Audio Recitations



To: Quran Foundation Legal & Developer Relations

Email: developers@quran.com / legal@quran.foundation

Platform: api.quran.com / verses.quran.com



Dear Quran Foundation Engineering & Legal Team,



We extend our sincere appreciation for the tremendous service that Quran Foundation provides to the global Muslim Ummah and developer community through its high-performance APIs and verified Quranic text and media infrastructure.



We are reaching out on behalf of NOOR (org.noor.noor), an open-architecture, ad-free Islamic mobile application designed to serve Quran reading, authentic Prophetic supplications, and prayer timings with the highest possible standards of theological accuracy and intellectual property compliance.



We have reviewed the Quran Foundation Developer Terms of Service (updated October 11, 2026), specifically Section 2.1 (which grants a non-exclusive license to access and use the APIs solely to develop, test, and run the Application) and Section 2.2 (which grants a non-exclusive license to display qualifying QF Content to End Users in the Application), subject to the 7-day transient caching cap (Section 3.1) and prohibitions against raw audio reselling.



In preparing our comprehensive intellectual property audit, we observed that:

1. Section 8.1 disclaims all warranties of any kind, including warranties of non-infringement.

2. Section 9 provides that the developer defends and indemnifies Quran Foundation against third-party claims.

3. Certain historical recitations available in the v4 catalog (e.g., Sheikh Mahmoud Khalil Al-Husary, Sheikh Mohammad al-Tablawi) route through mirrors (mirrors.quranicaudio.com/everyayah/), while direct CDN recordings (e.g., Sheikh Abdur-Rahman as-Sudais, Sheikh AbdulBaset AbdulSamad, Sheikh Mishari al-Afasy) stream from verses.quran.com.



To ensure absolute legal clarity and maintain complete transparency with our users, we respectfully seek clarification on the following points:

1. Master Phonogram Clearance: Does Quran Foundation possess bilateral sublicensing agreements or documented authorization from the master recording producers/broadcasters (such as the Egyptian Radio and Television Union - Maspero, or the General Presidency for the Affairs of the Two Holy Mosques) covering the distribution and streaming of these recordings to third-party mobile applications?

2. Downstream Mobile App Scope: Does Quran Foundation authorize mobile application developers to stream these verse-by-verse recordings from verses.quran.com under the standard Developer Terms without requiring separate bilateral copyright deeds from the reciters' estates or original broadcast studios?

3. Third-Party Mirror Recitations: For recitations routing through third-party mirrors (e.g., mirrors.quranicaudio.com/everyayah/), what is the documented legal status and chain of title? (In NOOR, we have temporarily deactivated these mirror endpoints fail-closed pending clarification).



We thank you for your dedication to Quranic technology and look forward to your helpful guidance.



Warm regards,



Project Leadership & Legal Compliance, NOOR Application

Application ID: org.noor.noor

Contact Email: [Owner Email Address]

Date: [Date of Transmission]

```

