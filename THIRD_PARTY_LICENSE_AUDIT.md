# Third-Party License Audit — NOOR | نور

**Audit Date:** December 1, 2026  
**Scope:** All Dart/Flutter dependencies, bundled databases, fonts, translations, Hadith corpora, audio assets, and visual assets in `c:\noor3\noor-flutter-scaffold-fixed\noor`.

> **Non-Relicensing Principle:**
> Nothing in `LICENSE-DRAFT.md` or `COPYRIGHT` relicenses, modifies, or
> overrides any third-party license. Every third-party component remains
> governed strictly by its own upstream license.

---

## Classification Key

- **`VERIFIED`**: Upstream license inspected and verified; attribution and redistribution terms are clear for non-commercial community distribution.
- **`UNVERIFIED`**: Redistribution rights or upstream license provenance cannot be independently confirmed from on-file documentation.
- **`REQUIRES_PERMISSION`**: Explicit permission, written agreement, or formal legal clearance is required before distribution.
- **`POTENTIAL_CONFLICT`**: Contradictory legal status, statutory conflict across jurisdictions, or conflict with NOOR's internal license register (`docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md`).

---

## 1. Religious Content, Fonts & Algorithmic Assets

| Asset / Component | Source & Author | Upstream License | Attribution Required? | Commercial Use (Upstream) | Modification | Classification | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `assets/database/noor.sqlite` (Quran Arabic Text, 6,236 Ayahs) | Tanzil Project (`https://tanzil.net`) | **CC BY 3.0** | Yes | Allowed | Prohibited (verbatim) | **`VERIFIED`** | Preserved verbatim; SHA-256 verified. |
| `assets/database/en.clearquran.txt` (English Translation) | Talal Itani (`https://blog.clearquran.com/download`) | **CC BY-ND 4.0** + explicit commercial waiver | Yes ("Translation by Talal Itani, ClearQuran.com") | Allowed (by author waiver) | Prohibited (verbatim wording) | **`VERIFIED`** | Active default translation in working tree. |
| `assets/database/en.pickthall.txt` (Pickthall 1930) | M. M. Pickthall (via Tanzil) | Under Legal Review (Life+70 vs Life+99/100) | Yes | **Not Authorized** | Permitted | **`REQUIRES_PERMISSION`** | Deleted from working-tree `assets/database/` & `pubspec.yaml`, but **still present in git commit `571ba33`**. |
| `assets/fonts/Amiri-*.ttf`, `AmiriQuran-Regular.ttf` | Khaled Hosny / AlifType | **SIL OFL 1.1** (`assets/fonts/OFL.txt`) | Yes (reserved font name) | Allowed | Allowed (OFL) | **`VERIFIED`** | Full `OFL.txt` bundled. |
| `assets/database/hadeethenc_nawawi_snapshot.json` (42 Hadiths) | HadeethEnc.com / Rowwad Translation Center | HadeethEnc Open Republication Terms (7 conditions) | Yes (publisher, source, v1.0.0) | Allowed (under 7 conditions) | Prohibited (verbatim) | **`VERIFIED`** | Verified via `verify_hadeethenc_snapshot.dart`. |
| `assets/database/hadeethenc_supplications_snapshot.json` (25 Supplications) | HadeethEnc.com / Rowwad Translation Center | HadeethEnc Open Republication Terms (7 conditions) | Yes (publisher, source, v1.0.0) | Allowed (under 7 conditions) | Prohibited (verbatim) | **`VERIFIED`** | Verified via `verify_hadeethenc_snapshot.dart`. |
| `lib/services/qibla/geomagnetic_service.dart` (WMM2025) | NOAA NCEI / BGS + AOSP `GeomagneticField` | **U.S. Public Domain** (17 U.S.C. § 105) + **Apache 2.0** | Yes (AOSP notice) | Allowed | Allowed | **`VERIFIED`** | 12/12 NOAA test vectors verified. |
| `lib/data/services/quran_transliterator.dart` | NOOR Project (original Dart code) | NOOR Project Copyright | Yes | Subject to NOOR license | Subject to NOOR license | **`VERIFIED`** | Replaced removed CC BY-SA 4.0 transliteration file. |

---

## 2. Audio Assets (Quran Recitations & Bundled Adhan)

| Asset / Component | Source & Author | Claimed License | Classification | Findings & Action Required |
| :--- | :--- | :--- | :--- | :--- |
| **Qari Anas Adam** (27 Surahs, streamed/cached) | Wikimedia Commons (`User:Anasskoko`) | **CC BY-SA 4.0** | **`UNVERIFIED`** / **`REQUIRES_PERMISSION`** | On-wiki `Own work` declaration exists; standalone audio files treated as Aggregate under CC BY-SA 4.0 Sec. 2(a)(4). No signed performer release or VRT/OTRS ticket on file. |
| **Aaqib Azeez** (114 Surahs) | Wikimedia Commons (`User:Atcovi`) | CC0 / CC BY-SA 4.0 | **`REQUIRES_PERMISSION`** | **Gated fail-closed** in `DefaultAudioProvider` (`AudioLicensingException`). Not distributed. |
| **EveryAyah / Quran Foundation API** (Al-Husary, Al-Minshawi, AbdulBaset, Alafasy, 12 QF reciters) | EveryAyah / QF CDN | Unverified / Commercial | **`REQUIRES_PERMISSION`** | **Gated fail-closed** (`AudioLicensingException`). Not distributed. |
| `assets/audio/adhan.mp3`, `adhan_makkah.mp3`, `adhan_fajr.mp3` *(working tree only)* | Sheikh Ali Ibn Ahmad Mala (via `github.com/Kiwifu/adhan-mp3`) | Labeled "Public Islamic Religious Broadcast" in `content-sources.json` | **`UNVERIFIED`** | No standard open-source license or written performer/master-rights release on file. **Do not publish to public GitHub until cleared.** |
| `assets/audio/adhan_alafasy.mp3` *(working tree only)* | Sheikh Mishary Rashid Alafasy (via `github.com/Kiwifu/adhan-mp3`) | Labeled "Public Islamic Religious Broadcast" in `content-sources.json` | **`POTENTIAL_CONFLICT`** | Living artist with commercial distribution rights. Conflicts with `NOOR_CONTENT_AND_LICENSE_REGISTER.md` gating Alafasy. **Do not publish.** |
| `assets/audio/adhan_abdulbasit.mp3` *(working tree only)* | Sheikh Abdul Basit Abdul Samad (via `archive.org`) | Labeled "Public Domain" in `content-sources.json` | **`POTENTIAL_CONFLICT`** | `NOOR_CONTENT_AND_LICENSE_REGISTER.md` notes Egyptian Law 82/2002 Art. 166 protects his recordings until Dec 31, 2038. **Do not publish.** |
| `assets/audio/adhan_refaat.mp3` *(working tree only)* | Sheikh Muhammad Refaat (d. 1950, via `archive.org`) | Labeled "Public Domain" (Egyptian Law 82/2002 Art. 160) | **`POTENTIAL_CONFLICT`** | Egyptian Life+50 expired in 2000, but U.S. pre-1972 sound recording rules (17 U.S.C. § 1401) may still apply. **Requires legal review before publishing.** |

---

## 3. Visual & Brand Assets

| Asset | Source | License | Classification | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `assets/images/noor_*.png` | NOOR Project | NOOR Project Copyright (see `BRANDING.md`) | **`VERIFIED`** | Original project branding assets. |
| Material Design Icons (Flutter SDK) | Google / Flutter | **Apache 2.0** | **`VERIFIED`** | Provided by Flutter framework. |

---

## 4. Direct Flutter & Dart Package Dependencies (`pubspec.yaml`)

All 22 direct dependencies were verified by inspecting their `LICENSE` files in `.dart_tool/package_config.json`:

| Package | License (Verified from `LICENSE` file) | Commercial Use | Redistribution | Classification |
| :--- | :--- | :--- | :--- | :--- |
| `flutter_riverpod` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `drift` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `drift_dev` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `sqlite3` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `sqlite3_flutter_libs` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `path_provider` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `path` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `crypto` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `flutter_secure_storage` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `shared_preferences` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `go_router` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `dio` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `flutter_local_notifications` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `timezone` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `just_audio` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `audio_service` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `geolocator` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `flutter_compass` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `adhan_dart` | MIT | Allowed | Allowed | **`VERIFIED`** |
| `intl` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `flutter_lints` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |
| `build_runner` | BSD-3-Clause | Allowed | Allowed | **`VERIFIED`** |

See also `licenses/THIRD_PARTY_NOTICES.md` and `licenses/content-sources.json` for full SHA-256 checksums and upstream URLs.
