import sys

# 1. Update licenses/THIRD_PARTY_NOTICES.md
with open('licenses/THIRD_PARTY_NOTICES.md', 'r', encoding='utf-8') as f:
    tpn = f.read()

# Fix Saheeh International line
tpn_target_1 = "| **`assets/database/en.sahih.txt`** (Saheeh International) | English Translation | Tanzil Translation Repository | Saheeh International (Abul Qasim Publishing House, 1997) | Commercial print copyright claimed by publisher. | Commercial: **Restricted**. | N/A | **`REMOVED_FROM_BUILD`** | Permanently purged from assets and release builds. Replaced by Pickthall (1930). |"
tpn_repl_1 = "| **`assets/database/en.sahih.txt`** (Saheeh International) | English Translation | Tanzil Translation Repository | Saheeh International (Abul Qasim Publishing House, 1997) | Commercial print copyright claimed by publisher. | Commercial: **Restricted**. | N/A | **`REMOVED_FROM_BUILD`** | Permanently purged from assets and release builds. Succeeded by ClearQuran (Talal Itani, 2012); Pickthall (1930) is also excluded from release builds pending legal review. |"
assert tpn_target_1 in tpn, "tpn_target_1 not found"
tpn = tpn.replace(tpn_target_1, tpn_repl_1, 1)

# Fix Aaqib Azeez / Anas Adam candidate table in THIRD_PARTY_NOTICES.md
tpn_target_2 = "| **Quran Audio Recitation** (Verified Open Licensing Collection) | **Wikimedia Commons \u2014 Aaqib Azeez Recitation Collection** (Complete 114 Surahs) | Qari Aaqib Azeez (User: Atcovi). Source: Wikimedia Commons ([Category:Recitations_of_the_Qur'an_by_Aaqib_Azeez](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | **CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs):** Released on Wikimedia Commons. Unmodified audio files streamed or cached as an Aggregate under CC BY-SA 4.0 Section 2(a)(4), with zero copyleft effect on application code. | Commercial: **Permitted**.<br>Bundling: Not bundled; streamed/cached on-demand. | Streaming: **Permitted**.<br>Theological integrity: Dedicated recording. Complete collection covering all 114 Surahs: 81 under CC0 1.0 Universal and 33 under CC BY-SA 4.0 International. | Recited by Aaqib Azeez, published on Wikimedia Commons (User: Atcovi). Surahs 1\u201336, 47\u201351, 53\u201362, 65\u201369, 71\u201374, 77, 83\u201384, 86\u201392, 94, 103\u2013104, 106\u2013111, 113, 114 under CC0 1.0; Surahs 37\u201346, 52, 63\u201364, 70, 75\u201376, 78\u201382, 85, 93, 95\u2013102, 105, 112 under CC BY-SA 4.0. | **Listed under CC0 1.0 (81 Surahs) & CC BY-SA 4.0 (33 Surahs) on the Wikimedia file page; uploader authority not independently verified.**<br>(Integrated into `DefaultAudioProvider` as `aaqib_azeez_cc0` and `AaqibAzeezCatalog`. Selectable in `ReciterSelectorSheet` with full 114-surah streaming and offline caching). |"
tpn_repl_2 = """| **Quran Audio Recitation** (Candidate Open Collection) | **Wikimedia Commons \u2014 Aaqib Azeez Recitation Collection** (Complete 114 Surahs) | Qari Aaqib Azeez; Uploader: User: Atcovi. Source: Wikimedia Commons ([Category:Recitations_of_the_Qur'an_by_Aaqib_Azeez](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | **CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs):** Listed on Wikimedia Commons. However, uploader authority for the underlying performer and sound recording has not been independently verified; no separate performer grant or VRT/OTRS ticket on file. | Commercial: Prohibited without rights verification.<br>Bundling: Prohibited.<br>Streaming/Download: **Gated fail-closed**. | Caching/Streaming: Blocked fail-closed in code (`AudioLicensingException`). | Recited by Aaqib Azeez, published on Wikimedia Commons (User: Atcovi). | **`GATED_UNVERIFIED \u2014 STRICTLY DISABLED FROM PLAYBACK AND SELECTION`**<br>(Excluded from active reciters fail-closed; attempting to stream or download throws `AudioLicensingException`). |
| **Quran Audio Recitation** (Audited Partial Collection) | **Wikimedia Commons \u2014 Qari Anas Adam Recitation Collection** (Partial 27 Surahs) | Qari Anas Adam; Uploader: User: Anasskoko (Wiki Loves Folklore 2021). Source: Wikimedia Commons ([Category:Audio files of the Quran by reciter](https://commons.wikimedia.org/wiki/Category:Audio_files_of_the_Quran_by_reciter)) | **CC BY-SA 4.0 International (27 Surahs):** Uploaded during Wiki Loves Folklore 2021 with source declared file-by-file as own work. Streamed or cached on-demand under the legal theory of an Aggregate (CC BY-SA 4.0 Section 2(a)(4)). | Commercial: **Permitted**.<br>Bundling: 0 files.<br>Streaming/Download: **Allowed for 27 Verified Surahs**. | Streaming: **Permitted for 27 Verified Surahs**.<br>Surahs 1, 69, 90\u2013114 available with transparent partial collection indicators. | Recited by Qari Anas Adam, published on Wikimedia Commons (User: Anasskoko - Wiki Loves Folklore 2021) under CC BY-SA 4.0 International. | **`RETAINED IN RELEASE WITH DOCUMENTED SCOPE (27 SURAHS, CC BY-SA 4.0) \u2014 EXTERNAL PERFORMER/COUNSEL VERIFICATION OUTSTANDING`**<br>(Integrated into `DefaultAudioProvider` as sole active reciter with documented 27-Surah scope, UI badge, and sidecar metadata). |"""
assert tpn_target_2 in tpn, "tpn_target_2 not found"
tpn = tpn.replace(tpn_target_2, tpn_repl_2, 1)

# Fix Product Policy Decision in THIRD_PARTY_NOTICES.md (lines 410-417)
tpn_target_3 = """  - *Aaqib Azeez Collection (114 Surahs):* Listed under CC0 1.0 Universal (81 Surahs) & CC BY-SA 4.0 International (33 Surahs) on the Wikimedia file pages; uploader authority not independently verified. Streamed or cached on-demand under the legal theory of an Aggregate (CC BY-SA 4.0 Section 2(a)(4); unconfirmed interpretation pending formal counsel review).
  - *Qari Anas Adam Collection (27 Surahs):* Listed under CC BY-SA 4.0 International on the Wikimedia file pages; uploader authority not independently verified. Streamed or cached on-demand under the legal theory of an Aggregate (CC BY-SA 4.0 Section 2(a)(4); unconfirmed interpretation pending formal counsel review).
- **Product Policy Decision:**
  1. Only Aaqib Azeez and Anas Adam are enabled for selection and playback, with per-surah license transparency.
  2. All unverified reciters (EveryAyah and Quran Foundation) are completely withheld from the UI and fail closed with `AudioLicensingException`.
  1. The verified public domain partial collection by Aaqib Azeez is enabled as NOOR's default active reciter.
  2. Unverified classical reciters (Husary, Minshawy, AbdulBaset, Alafasy) remain listed under "Reciters Under Clearance Review" with lock icons and explanatory legal provenance dialogs. Any attempt to download or stream unverified reciters triggers `AudioLicensingException` fail-closed.
  3. Release licensing gate checks and ensures all active assets meet verified open licensing criteria."""

tpn_repl_3 = """  - *Aaqib Azeez Collection (114 Surahs):* Listed under CC0 1.0 Universal (81 Surahs) & CC BY-SA 4.0 International (33 Surahs) on the Wikimedia file pages by uploader User: Atcovi. Uploader authority for the underlying performer and sound recording has not been independently verified (no VRT/OTRS ticket or signed performer contract). Strictly disabled from playback and selection fail-closed behind `AudioLicensingException`.
  - *Qari Anas Adam Collection (27 Surahs):* Declared under CC BY-SA 4.0 International by uploader User: Anasskoko during Wiki Loves Folklore 2021 as own work. Retained as NOOR's sole active reciter with documented 27-Surah scope (Surahs 1, 69, 90\u2013114), prominent UI badges, and companion sidecar metadata (.attribution.json). Zero audio files bundled in the APK binary. Formal counsel review and direct performer contract remain external release blockers prior to commercial store distribution.
- **Product Policy Decision:**
  1. Only Qari Anas Adam (27 Surahs) is enabled as an active reciter with documented partial scope and transparent attribution.
  2. All unverified reciters (Aaqib Azeez, EveryAyah, KFGQPC, and Quran Foundation) are completely disabled from runtime selection and playback fail-closed with `AudioLicensingException`.
  3. Release licensing gate checks and verifies that only cleared assets with documented scope are active, and no unauthorized recordings are bundled or selectable."""

assert tpn_target_3 in tpn, "tpn_target_3 not found"
tpn = tpn.replace(tpn_target_3, tpn_repl_3, 1)

with open('licenses/THIRD_PARTY_NOTICES.md', 'w', encoding='utf-8', newline='') as f:
    f.write(tpn)
print("Updated THIRD_PARTY_NOTICES.md successfully.")


# 2. Update docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md
with open('docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md', 'r', encoding='utf-8') as f:
    reg = f.read()

# Fix line 61 in register
reg_target_1 = """| **Wikimedia Commons Audio: Anasskoko (Anas Adam)** | Audio Recitation (Murattal & Mujawwad, VBR MP3) | Wikimedia Commons ([Category:Recitations of the Qur'an by Anasskoko (Anas Adam)](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | Named: Anasskoko (Anas Adam); Uploader: User: Atcovi | CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs) | Bundling: 0 files.<br>Streaming/Download: 114 Surahs. | Yes (Audio player, selector, Ayah sheet) | **Listed under CC0 1.0 (81 Surahs) & CC BY-SA 4.0 (33 Surahs) on the Wikimedia file pages; uploader authority not independently verified.** | Complete 114-Surah collection. Streamed live or cached on-demand under the legal theory of an Aggregate (CC BY-SA 4.0 Sec. 2(a)(4); unconfirmed interpretation pending formal counsel review). Licensor authority relies on on-wiki declaration by uploader User:Atcovi; no external VRT/OTRS ticket or signed contract on file; performer direct grant not proven. |"""

reg_repl_1 = """| **Wikimedia Commons Audio: Aaqib Azeez** | Audio Recitation (Murattal & Mujawwad, VBR MP3) | Wikimedia Commons ([Category:Recitations of the Qur'an by Aaqib Azeez](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | Performer: Aaqib Azeez; Uploader: User: Atcovi | CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs) | Bundling: 0 files.<br>Streaming/Download: **Gated / Disabled**. | Withheld from active UI | **`GATED_UNVERIFIED \u2014 STRICTLY DISABLED FROM PLAYBACK AND SELECTION`** | Complete 114-Surah collection. Licensor authority relies on on-wiki declaration by uploader User:Atcovi; uploader authority for underlying performer/master recording not independently verified. No external VRT/OTRS ticket or signed contract on file. Excluded from active reciters fail-closed behind `AudioLicensingException`. |"""

assert reg_target_1 in reg, "reg_target_1 not found"
reg = reg.replace(reg_target_1, reg_repl_1, 1)

# Fix line 63 in register
reg_target_2 = """| **Wikimedia Commons Audio: Anas Adam** | Audio Recitation (Murattal, OGG Vorbis) | Wikimedia Commons ([Category:Recitations of the Qur'an by Anas Adam](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Anas_Adam)) | Named: Qari Anas Adam; Uploader: User: Anasskoko | Creative Commons Attribution-ShareAlike 4.0 International (**CC BY-SA 4.0**) | Bundling: 0 files.<br>Streaming/Download: 27 Surahs. | Yes (Audio player, selector, Ayah sheet) | **Listed under CC BY-SA 4.0 on the Wikimedia file pages; uploader authority not independently verified.** | Covers 27 Surahs (1, 69, 90\u2013114) recorded during Wiki Loves Folklore 2021. Streamed live or cached on-demand as an Aggregate. Licensor authority relies on on-wiki declaration by uploader User:Anasskoko; no external VRT/OTRS ticket on file; performer direct grant not proven. |"""

reg_repl_2 = """| **Wikimedia Commons Audio: Qari Anas Adam (User: Anasskoko)** | Audio Recitation (Murattal, OGG Vorbis) | Wikimedia Commons ([Category:Audio files of the Quran by reciter](https://commons.wikimedia.org/wiki/Category:Audio_files_of_the_Quran_by_reciter)) | Performer: Qari Anas Adam; Uploader: User: Anasskoko (Wiki Loves Folklore 2021) | Creative Commons Attribution-ShareAlike 4.0 International (**CC BY-SA 4.0**) | Bundling: 0 files.<br>Streaming/Download: **Allowed for 27 Verified Surahs**. | Yes (Audio player, selector, Ayah sheet) | **Individually declared as own work under CC BY-SA 4.0 on Wikimedia Commons; external performer/counsel verification outstanding.** | Covers 27 Surahs (1, 69, 90\u2013114) recorded during Wiki Loves Folklore 2021. Retained as sole active partial reciter in release with clear UI badge and companion sidecar metadata. Licensor authority relies on on-wiki declaration by uploader User:Anasskoko; direct signed contract or VRT/OTRS ticket remains an external blocker prior to commercial store distribution. |"""

assert reg_target_2 in reg, "reg_target_2 not found"
reg = reg.replace(reg_target_2, reg_repl_2, 1)

# Fix line 85 in register
reg_target_3 = "| **`assets/database/en.sahih.txt`** (Saheeh International) | English Translation | Tanzil Translation Repository | Saheeh International (Abul Qasim Publishing House, 1997) | Commercial print copyright claimed by publisher. | Commercial: **Restricted**. | N/A | **`REMOVED_FROM_BUILD`** | Permanently purged from assets and release builds. Replaced by Pickthall (1930). |"
reg_repl_3 = "| **`assets/database/en.sahih.txt`** (Saheeh International) | English Translation | Tanzil Translation Repository | Saheeh International (Abul Qasim Publishing House, 1997) | Commercial print copyright claimed by publisher. | Commercial: **Restricted**. | N/A | **`REMOVED_FROM_BUILD`** | Permanently purged from assets and release builds. Succeeded by ClearQuran (Talal Itani, 2012); Pickthall (1930) is also excluded from release builds pending legal review. |"
assert reg_target_3 in reg, "reg_target_3 not found"
reg = reg.replace(reg_target_3, reg_repl_3, 1)

# Fix line 615 in register
reg_target_4 = """| **Quran Audio Recitation** (Verified Open Licensing Collection) | **Wikimedia Commons \u2014 Anasskoko (Anas Adam) Recitation Collection** (Complete 114 Surahs) | Named: Qari Anasskoko (Anas Adam); Uploader: User: Atcovi. Source: Wikimedia Commons ([Category:Recitations_of_the_Qur'an_by_Aaqib_Azeez](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | **CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs):** Released on Wikimedia Commons. Unmodified audio files streamed or cached as an Aggregate under CC BY-SA 4.0 Section 2(a)(4). Licensor authority relies on on-wiki uploader assertion; no external VRT/OTRS ticket or signed contract on file; performer direct grant not proven. | Commercial: **Permitted**.<br>Bundling: Not bundled; streamed/cached on-demand. | Streaming: **Permitted**.<br>Theological integrity: Dedicated recording. Complete collection covering all 114 Surahs: 81 under CC0 1.0 Universal and 33 under CC BY-SA 4.0 International. | Recited by Anasskoko (Anas Adam), published on Wikimedia Commons (User: Atcovi). Surahs 1\u201336, 47\u201351, 53\u201362, 65\u201369, 71\u201374, 77, 83\u201384, 86\u201392, 94, 103\u2013104, 106\u2013111, 113, 114 under CC0 1.0; Surahs 37\u201346, 52, 63\u201364, 70, 75\u201376, 78\u201382, 85, 93, 95\u2013102, 105, 112 under CC BY-SA 4.0. | **`VERIFIED USABLE UNDER LOCATED LICENSE (COMPLETE 114-SURAH COLLECTION INTEGRATED)`**<br>(Integrated into `DefaultAudioProvider` as `anas_adam_cc_by_sa` and `AaqibAzeezCatalog`. Selectable in `ReciterSelectorSheet` with full 114-surah streaming and offline caching). |"""

reg_repl_4 = """| **Quran Audio Recitation** (Candidate Open Collection) | **Wikimedia Commons \u2014 Aaqib Azeez Recitation Collection** (Complete 114 Surahs) | Performer: Qari Aaqib Azeez; Uploader: User: Atcovi. Source: Wikimedia Commons ([Category:Recitations_of_the_Qur'an_by_Aaqib_Azeez](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez)) | **CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 International (33 Surahs):** Listed on Wikimedia Commons. However, uploader authority for underlying performer/master recording has not been independently verified; no separate performer grant or VRT/OTRS ticket on file. | Commercial: Prohibited without rights verification.<br>Bundling: Prohibited.<br>Streaming/Download: **Gated fail-closed**. | Caching/Streaming: Blocked fail-closed in code (`AudioLicensingException`). | Recited by Aaqib Azeez, published on Wikimedia Commons (User: Atcovi). | **`GATED_UNVERIFIED \u2014 STRICTLY DISABLED FROM PLAYBACK AND SELECTION`**<br>(Excluded from active reciters fail-closed; attempting to stream or download throws `AudioLicensingException`). |"""

assert reg_target_4 in reg, "reg_target_4 not found"
reg = reg.replace(reg_target_4, reg_repl_4, 1)

# Fix line 617 in register
reg_target_5 = """| **Quran Audio Recitation** (Verified Open Licensing Collection) | **Wikimedia Commons \u2014 Anas Adam Recitation Collection** (Partial 27 Surahs) | Named: Qari Anas Adam; Uploader: User: Anasskoko. Source: Wikimedia Commons ([Category:Recitations_of_the_Qur'an_by_Anas_Adam](https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Anas_Adam)) | **CC BY-SA 4.0 International (27 Surahs):** Released on Wikimedia Commons during Wiki Loves Folklore 2021. Unmodified audio files streamed or cached as an Aggregate under CC BY-SA 4.0 Section 2(a)(4). Licensor authority relies on on-wiki uploader assertion; no external VRT/OTRS ticket on file; performer direct grant not proven. | Commercial: **Permitted**.<br>Bundling: Not bundled; streamed/cached on-demand. | Streaming: **Permitted for 27 Surahs**.<br>Surahs 1, 69, 90\u2013114 available. | Recited by Anas Adam, published on Wikimedia Commons (User: Anasskoko). | **`VERIFIED USABLE UNDER LOCATED LICENSE (PARTIAL 27-SURAH COLLECTION INTEGRATED)`**<br>(Integrated into `DefaultAudioProvider` as `anas_adam_cc_by_sa` and `AnasAdamCatalog`. Selectable in `ReciterSelectorSheet` with 27-surah streaming and offline caching). |"""

reg_repl_5 = """| **Quran Audio Recitation** (Audited Partial Collection) | **Wikimedia Commons \u2014 Qari Anas Adam Recitation Collection** (Partial 27 Surahs) | Performer: Qari Anas Adam; Uploader: User: Anasskoko (Wiki Loves Folklore 2021). Source: Wikimedia Commons ([Category:Audio files of the Quran by reciter](https://commons.wikimedia.org/wiki/Category:Audio_files_of_the_Quran_by_reciter)) | **CC BY-SA 4.0 International (27 Surahs):** Uploaded during Wiki Loves Folklore 2021 with source declared file-by-file as own work. Streamed or cached on-demand under the legal theory of an Aggregate (CC BY-SA 4.0 Section 2(a)(4)). | Commercial: **Permitted**.<br>Bundling: 0 files.<br>Streaming/Download: **Allowed for 27 Verified Surahs**. | Streaming: **Permitted for 27 Verified Surahs**.<br>Surahs 1, 69, 90\u2013114 available with transparent partial collection indicators. | Recited by Qari Anas Adam, published on Wikimedia Commons (User: Anasskoko - Wiki Loves Folklore 2021) under CC BY-SA 4.0 International. | **`RETAINED IN RELEASE WITH DOCUMENTED SCOPE (27 SURAHS, CC BY-SA 4.0) \u2014 EXTERNAL PERFORMER/COUNSEL VERIFICATION OUTSTANDING`**<br>(Integrated into `DefaultAudioProvider` as sole active reciter with documented 27-Surah scope, UI badge, and sidecar metadata). |"""

assert reg_target_5 in reg, "reg_target_5 not found"
reg = reg.replace(reg_target_5, reg_repl_5, 1)

# Fix lines 827-837 in register
reg_target_6 = """  - *Wikimedia Commons Independent Reciters (Anasskoko (Anas Adam) & Anas Adam):*

    * **Anasskoko (Anas Adam):** Complete 114-Surah collection (81 Surahs under CC0 1.0 Universal, 33 Surahs under CC BY-SA 4.0 International). Uploaded by `User:Atcovi`.

    * **Anas Adam:** Partial 27-Surah collection (Surahs 1, 69, 90\u2013114 under CC BY-SA 4.0 International). Uploaded by `User:Anasskoko`.

    * **Evidence & Uncertainties:** Licensor authority relies on on-wiki uploader declarations. Neither collection includes an external Wikimedia VRT/OTRS ticket or attached signed agreement from the named performer. The audit does NOT claim the performers personally granted or signed the licenses. Unmodified audio files are streamed or cached on-demand as an Aggregate under CC BY-SA 4.0 Section 2(a)(4).

- **Product Policy Decision:**

  1. Only recordings with item-specific open licensing evidence (Anasskoko (Anas Adam), Anas Adam) are enabled for playback and selection.

  2. All 12 Quran Foundation reciters and all EveryAyah reciters are **completely disabled from playback and selection** in NOOR. They are NOT presented as usable."""

reg_repl_6 = """  - *Wikimedia Commons Audio Collections (Aaqib Azeez & Qari Anas Adam):*

    * **Aaqib Azeez:** Complete 114-Surah collection (81 Surahs under CC0 1.0 Universal, 33 Surahs under CC BY-SA 4.0 International). Uploaded by `User:Atcovi`. Uploader authority for underlying performer/master recording not verified. Disabled fail-closed behind `AudioLicensingException`.

    * **Qari Anas Adam:** Partial 27-Surah collection (Surahs 1, 69, 90\u2013114 under CC BY-SA 4.0 International). Uploaded by `User:Anasskoko` during Wiki Loves Folklore 2021 with 'own work' declaration. Retained as NOOR's sole active reciter with documented 27-Surah scope.

    * **Evidence & Uncertainties:** Licensor authority relies on on-wiki uploader declarations. Neither collection includes an external Wikimedia VRT/OTRS ticket or signed agreement from the named performer. Formal performer/counsel verification remains an external blocker prior to commercial store distribution.

- **Product Policy Decision:**

  1. Only Qari Anas Adam (27 Surahs) is enabled as an active reciter with documented partial scope and transparent attribution.

  2. All other reciters (Aaqib Azeez, EveryAyah, KFGQPC, and Quran Foundation) are **completely disabled from playback and selection** in NOOR. They are NOT presented as usable."""

assert reg_target_6 in reg, "reg_target_6 not found"
reg = reg.replace(reg_target_6, reg_repl_6, 1)

# Fix line 1465 in register
reg_target_7 = """| **`anas_adam_cc_by_sa`** | Qari Anasskoko (Anas Adam) (Hafs 'an 'Asim) | CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 (33 Surahs) via Wikimedia Commons (Uploader: User:Atcovi; direct grant not proven) | **Listed under CC0 1.0 & CC BY-SA 4.0 on the Wikimedia file page; uploader authority not independently verified** (114 Surahs) | Selectable in catalog, download manager, and player bar |

| **`anas_adam_cc_by_sa`** | Qari Anas Adam (Hafs 'an 'Asim) | CC BY-SA 4.0 International via Wikimedia Commons (Uploader: User:Anasskoko; direct grant not proven) | **Listed under CC BY-SA 4.0 on the Wikimedia file page; uploader authority not independently verified** (27 Surahs: 1, 69, 90\u2013114) | Selectable in catalog, download manager, and player bar with partial collection badges |"""

reg_repl_7 = """| **`aaqib_azeez_cc0`** | Qari Aaqib Azeez (Hafs 'an 'Asim) | CC0 1.0 Universal (81 Surahs) / CC BY-SA 4.0 (33 Surahs) via Wikimedia Commons (Uploader: User:Atcovi; direct grant not proven) | **`DISABLED / GATED FAIL-CLOSED`** (114 Surahs; uploader authority unverified) | Completely removed from selectable UI list. Gated fail-closed behind `AudioLicensingException` in code. |

| **`anas_adam_cc_by_sa`** | Qari Anas Adam (Hafs 'an 'Asim) | CC BY-SA 4.0 International via Wikimedia Commons (Uploader: User:Anasskoko; own work declaration) | **Retained with documented scope** (27 Surahs: 1, 69, 90\u2013114; external performer confirmation outstanding) | Selectable in catalog, download manager, and player bar with partial collection badges |"""

assert reg_target_7 in reg, "reg_target_7 not found"
reg = reg.replace(reg_target_7, reg_repl_7, 1)

# Fix lines 1580-1605 in register
reg_target_8 = """     * Anasskoko (Anas Adam): `https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez`

     * Anas Adam: `https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Anas_Adam`

   - **Exact License Deeds:**

     * Anasskoko (Anas Adam): 81 Surahs under **CC0 1.0 Universal Public Domain Dedication**; 33 Surahs under **CC BY-SA 4.0 International**. Distributed as an Aggregate under Section 2(a)(4), with transparent per-surah licensing deeds.

     * Anas Adam: 27 Surahs under **CC BY-SA 4.0 International** (Surahs 1, 69, 90\u2013114).

   - **Author & Uploader Identity:**

     * Anasskoko (Anas Adam): Named author is Anasskoko (Anas Adam); uploaded by Wikimedia account `User:Atcovi`.

     * Anas Adam: Named author is Qari Anas Adam; uploaded by Wikimedia account `User:Anasskoko` as part of Wiki Loves Folklore 2021.

   - **Licensor Authority Evidence & Stated Uncertainties:**

     * Licensor authority rests on the on-wiki assertions made by the uploaders (`User:Atcovi` and `User:Anasskoko`).

     * Neither file set includes an independent external Wikimedia VRT/OTRS ticket verification, registered corporate contract, or signed performer agreement.

     * **Explicit Audit Disclosure:** This software licensing audit does NOT claim that the performers personally granted or signed the licenses. The clearance verdict is based on the documented public on-wiki licensing metadata, and this uncertainty is transparently reported.

   - **Classification:** **`CLEARED & ACTIVE`** (Streaming and on-demand caching enabled as an Aggregate)."""

reg_repl_8 = """     * Aaqib Azeez: `https://commons.wikimedia.org/wiki/Category:Recitations_of_the_Qur%27an_by_Aaqib_Azeez`

     * Qari Anas Adam: `https://commons.wikimedia.org/wiki/Category:Audio_files_of_the_Quran_by_reciter`

   - **Exact License Deeds & Status:**

     * Aaqib Azeez (114 Surahs): Listed under **CC0 1.0 Universal** (81 Surahs) & **CC BY-SA 4.0 International** (33 Surahs) on Wikimedia Commons by uploader `User:Atcovi`. Uploader authority unverified. **Gated fail-closed behind AudioLicensingException; disabled from selection and playback.**

     * Qari Anas Adam (27 Surahs): Declared under **CC BY-SA 4.0 International** (Surahs 1, 69, 90\u2013114) during Wiki Loves Folklore 2021 as own work by uploader `User:Anasskoko`. **Retained with documented scope as NOOR's sole active reciter.**

   - **Author & Uploader Identity:**

     * Aaqib Azeez: Performer is Qari Aaqib Azeez; uploaded by Wikimedia account `User:Atcovi`.

     * Qari Anas Adam: Performer is Qari Anas Adam; uploaded by Wikimedia account `User:Anasskoko` (Nigeria) during Wiki Loves Folklore 2021.

   - **Licensor Authority Evidence & Stated Uncertainties:**

     * Licensor authority rests on the on-wiki assertions made by the uploaders.

     * Neither file set includes an independent external Wikimedia VRT/OTRS ticket verification, registered corporate contract, or signed performer agreement.

     * **Explicit Audit Disclosure:** This software licensing audit does NOT claim that the performers personally granted or signed the licenses. Formal counsel review and direct performer agreements remain external release blockers prior to commercial store distribution."""

assert reg_target_8 in reg, "reg_target_8 not found"
reg = reg.replace(reg_target_8, reg_repl_8, 1)

with open('docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md', 'w', encoding='utf-8', newline='') as f:
    f.write(reg)
print("Updated NOOR_CONTENT_AND_LICENSE_REGISTER.md successfully.")
