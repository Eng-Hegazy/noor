# NOOR Content Licensing & Legal Provenance Register

This document registers the strict legal provenance, licensing models, commercial redistribution suitability, and integrity hashes for all religious and computational datasets bundled within NOOR (نور).

---

## 1. Content Provenance Table

| Content | Bundled Dataset | Provider / Author | License | Commercial Redistribution | Hash / Verification |
|---|---|---|---|---|---|
| **Qur'an Arabic Text** | `assets/database/noor.sqlite` | Tanzil Project (tanzil.net) | **CC BY 3.0** | Allowed with attribution | SHA-256: `bf4f57b968d03f4131c070b1e285da9be0e0a108a21c910e872801ca273312c8` |
| **Qur'an Transliteration (English Latin)** | `assets/database/en.transliteration.txt` | Risan Bagja Pradana (`quran-json@3.1.2`) | **CC BY 4.0** | **Allowed (commercial & distribution permitted)** | SHA-256: `24064dae0ef39f1870dc3d2caa39e5fd4bc75320c37214031cf94aa67bb83875` |
| **Qur'an Typography** | `assets/fonts/AmiriQuran-Regular.ttf` | Khaled Hosny | **SIL OFL 1.1** | Allowed with license text bundled | SHA-256 verified; OFL.txt bundled in app |
| **Qur'an Meaning / Translation** | `assets/database/en.sahih.txt` | Saheeh International (via Tanzil) | **CC BY 3.0** | Allowed with attribution | Sourced from verified Tanzil corpus |
| **Prayer Times Algorithm** | On-device calculation | `adhan_dart` | **MIT License** | Allowed for commercial apps | Pure astronomical math, no server dependency |
| **Global City Database (100+ cities)** | `lib/services/location/city_database.dart` | Noor Engine / OpenStreetMap / GeoNames | **ODbL / Public Domain** | Free for commercial distribution | Offline static table; exact coordinates verified |
| **Qibla & WMM2025 Declination** | `lib/services/qibla/geomagnetic_service.dart` | NOAA / NCEI WMM2025 | **Public Domain (US Gov)** | Free for commercial distribution | Magnetic north to true north correction |
| **Hadith Selection** | `lib/data/content_providers/hadith_content_provider.dart` | An-Nawawi 40 Hadith | **Public Domain Islamic Heritage** | Educational / religious use | Sourced with complete primary Sanad & grading |
| **Adhkar / Remembrance** | `lib/data/content_providers/adhkar_content_provider.dart` | Canonical Prophetic Adhkar | **Public Domain Islamic Heritage** | Religious / non-proprietary | Individually cross-referenced with Hadith |

---

## 2. English Quran Transliteration Provenance Details

* **Identifier**: `quran-json@3.1.2 / dist/chapters/en/*.json`
* **Author**: Risan Bagja Pradana (`risanbagja@gmail.com`)
* **Repository**: [https://github.com/risan/quran-json](https://github.com/risan/quran-json)
* **License**: Creative Commons Attribution 4.0 International ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/))
* **Legal Suitability**: Under CC BY 4.0, users are legally permitted to share, copy, redistribute, remix, and build upon the material in any medium or format for **any purpose, including commercial applications and app stores**, provided that appropriate attribution is maintained and license terms are indicated.
* **Corpus Scope**: Complete 114 Surahs, 6,236 Ayahs.
* **Phonetic Standard**: Rigorous Latin transliteration of the Hafs narration from Asim (e.g. `Bismi Allahi alrrahmani alrraheemi`, `Alhamdu lillahi rabbi alAAalameena`).
* **Integrity SHA-256**: `24064dae0ef39f1870dc3d2caa39e5fd4bc75320c37214031cf94aa67bb83875`
* **App Attribution**: Prominently displayed in **Settings → Content Integrity & Legal Licensing** and in the documentation.
