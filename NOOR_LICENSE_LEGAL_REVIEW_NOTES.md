# NOOR | نور — License & Legal Review Notes

**Prepared For:** Legal Counsel & Project Maintainers  
**Date:** December 2, 2026  
**Status:** Summary of open legal questions requiring professional review before finalizing `LICENSE` and `CLA`.

---

## 1. Custom Non-Commercial License (`LICENSE-DRAFT.md`)

1. **Not OSI-Approved Open Source:** The proposed *NOOR Community Non-Commercial Source License* restricts commercial use and commercial redistribution. It must **not** be described as "OSI-approved open source" (e.g., MIT/Apache/GPL).
2. **Enforceability & Definitions:** Counsel should define "commercial use," "commercial redistribution," and "non-commercial charitable/educational use" clearly across target jurisdictions (e.g., Egypt, EU, UK, US).
3. **Rights Holder Designation:** Confirm the exact legal name of the rights holder (individual vs. non-profit foundation/entity) to replace the placeholder `NOOR Project` in `COPYRIGHT` and `LICENSE`.
4. **App Store Compatibility:** Confirm that publishing source code under a non-commercial source license does not conflict with Google Play or Apple App Store distribution of official builds by the rights holder.

## 2. Contributor License Agreement (`CLA-DRAFT.md`)

1. **Copyright Retention:** Contributors retain copyright to their contributions and grant a perpetual, non-exclusive license to NOOR.
2. **No Retroactive Binding:** Existing commits cannot be retroactively bound without explicit contributor consent.
3. **Dual-Licensing / Commercial Exception:** Clarify whether the rights holder may ever grant written commercial exceptions for code containing third-party contributions, or whether all community-contributed code remains strictly non-commercial.

## 3. Third-Party Content Questions

1. **Tanzil Quran Text (`CC BY 3.0`):** Preserved verbatim in `assets/database/noor.sqlite` with attribution. Compatible with non-commercial distribution; ensure attribution remains visible in `README.md`, `THIRD_PARTY_NOTICES.md`, and in-app Settings/Provenance.
2. **ClearQuran (`CC BY-ND 4.0` + Author Waiver):** Talal Itani's explicit waiver permits commercial and non-commercial distribution provided wording is verbatim and credited.
3. **HadeethEnc Snapshots:** Subject to 7 republication conditions (verbatim text, attribution, version `v1.0.0`, full commentary via `HadeethEncDetailSheet`, contact route, verification tool, ad-free). All 7 are currently satisfied.
4. **KFGQPC Audio (`KfgqpcAudioCatalog`):** `licenses/content-sources.json` records KFGQPC's official public-use grant, and `lib/services/audio/kfgqpc_audio_catalog.dart` sets `isLicenseVerified: true`, yet `test/services/audio/kfgqpc_audio_catalog_test.dart` still asserts `isFalse`. Counsel/maintainers should confirm the intended status.
5. **Qari Anas Adam (`CC BY-SA 4.0`):** Uploaded to Wikimedia Commons by `User:Anasskoko` as `Own work`. Confirm whether on-wiki declaration suffices or a direct performer release is needed, and confirm `Aggregate` treatment under CC BY-SA 4.0 Sec. 2(a)(4).
6. **Local `assets/audio/*.mp3` (Excluded from Git):** Do **not** publish `adhan_alafasy.mp3` (living artist), `adhan_abdulbasit.mp3` (Egyptian Law 82/2002 Art. 166), or unverified `adhan*.mp3` files without written clearances.
7. **Pickthall (1930):** Removed from working tree, but still exists in Git commit `571ba33`. Remains `COMMERCIAL_DISTRIBUTION_NOT_AUTHORIZED` pending legal review.
