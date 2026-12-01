# Ownership, Rights & Intellectual Property Boundaries — NOOR | نور

> **Legal Status Notice:**
> This document records the factual ownership boundaries of materials in the
> NOOR repository. Proposed licensing terms in [`LICENSE-DRAFT.md`](LICENSE-DRAFT.md)
> and [`CLA-DRAFT.md`](CLA-DRAFT.md) are **DRAFTS awaiting formal legal review**
> and are not yet binding legal agreements.

---

## 1. Original Project Ownership

- **Original Codebase & Documentation:** Copyright © 2026 NOOR Project. All
  Rights Reserved, except where explicitly stated otherwise (`COPYRIGHT`).
- **Scope of NOOR Project Ownership:** Original Dart/Flutter source code in
  `lib/`, custom Android/iOS platform code in `android/` and `ios/` (excluding
  Flutter/Gradle/plugin templates), original tests in `test/`, original project
  documentation, and original NOOR brand assets in `assets/images/noor_*.png`.
- **No Unverified Legal Entity Claims:** This repository does not assert an
  incorporated legal entity or registered trademark until verified and recorded
  by legal counsel.

---

## 2. Contributor Ownership

- Under [`CLA-DRAFT.md`](CLA-DRAFT.md), contributors **retain copyright** to
  their original contributions.
- No contributor is retroactively bound by `CLA-DRAFT.md` prior to its formal
  legal approval and explicit acceptance.
- External pull requests should not be merged under ambiguous legal terms until
  `LICENSE` and `CLA` are finalized.

---

## 3. Third-Party Content & Package Boundaries (Not Owned by NOOR Project)

The NOOR Project does **not** claim copyright ownership over third-party
materials. Each remains governed strictly by its upstream license:

| Category | Owner / Source | Governing License | Reference |
| :--- | :--- | :--- | :--- |
| **Quran Arabic Text** | Tanzil Project (`https://tanzil.net`) | **CC BY 3.0** (verbatim required) | `assets/database/noor.sqlite` |
| **Quran English Translation** | Talal Itani (`ClearQuran.com`) | **CC BY-ND 4.0** + author commercial waiver | `assets/database/en.clearquran.txt` |
| **Amiri & Amiri Quran Fonts** | Khaled Hosny / AlifType | **SIL OFL 1.1** | `assets/fonts/OFL.txt` |
| **Hadith & Supplications** | Rowwad Translation Center / HadeethEnc.com | HadeethEnc Open Republication Terms (7 conditions) | `assets/database/hadeethenc_*.json` |
| **Geomagnetic Model (WMM2025)** | NOAA NCEI / BGS & AOSP | U.S. Public Domain (17 U.S.C. § 105) + **Apache 2.0** | `lib/services/qibla/geomagnetic_service.dart` |
| **Flutter & Dart Packages** | Respective package authors | **MIT** / **BSD-3-Clause** | `pubspec.yaml` / `THIRD_PARTY_LICENSE_AUDIT.md` |
| **Audio Recitations** | Respective reciters / Wikimedia / CDNs | **UNCONFIRMED** or **GATED** (`AudioLicensingException`) | `THIRD_PARTY_LICENSE_AUDIT.md` |

---

## 4. Brand & Commercial Rights Reservation

- **Brand Rights:** Software copyright is separate from brand/trademark rights.
  See [`BRANDING.md`](BRANDING.md) for rules protecting the **NOOR | نور** name,
  logo, and emblem against misleading unofficial forks.
- **Commercial Exploitation Reserved:** Until a final binding `LICENSE` is
  published, all commercial use, commercial redistribution, or paid-service
  integration of original NOOR code requires prior written authorization from
  the NOOR Project rights holder.
