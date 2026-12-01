# Legal Review Checklist — NOOR | نور

This checklist tracks all open legal, licensing, and scholarly review items
required before finalizing `LICENSE`, `CLA`, or commercial/store distribution.

---

## 1. Open-Source / Non-Commercial License & CLA

- [ ] **Review `LICENSE-DRAFT.md`:** Qualified legal counsel to review the
      proposed *NOOR Community Non-Commercial Source License*, verify
      enforceability across target jurisdictions, and designate the final legal
      rights holder.
- [ ] **Review `CLA-DRAFT.md`:** Counsel to finalize contributor license terms
      (retaining contributor copyright while granting maintenance/distribution
      rights) before accepting external pull requests.
- [ ] **Publish Binding `LICENSE`:** Replace draft-only status only after
      formal legal sign-off.

---

## 2. Third-Party Content & Audio Clearances

- [ ] **Bundled Adhan Audio (`assets/audio/*.mp3`):**
      Resolve licensing and performer/master-recording clearances for the 6
      Adhan files currently present in the local working tree
      (`adhan.mp3`, `adhan_makkah.mp3`, `adhan_fajr.mp3`,
      `adhan_abdulbasit.mp3`, `adhan_refaat.mp3`, `adhan_alafasy.mp3`).
      In particular, `adhan_alafasy.mp3` (living artist) and
      `adhan_abdulbasit.mp3` (Egyptian Law 82/2002 Art. 166) conflict with
      earlier gated assessments in `docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md`.
      Do **not** distribute publicly until cleared or replaced.
- [ ] **Qari Anas Adam Audio (Wikimedia Commons CC BY-SA 4.0):**
      Confirm whether on-wiki `Own work` declaration by `User:Anasskoko` is
      sufficient for target distribution or requires direct performer release.
- [ ] **Pickthall (1930) English Translation:**
      Remains `RESEARCH_COMPLETED — LEGAL_REVIEW_REQUIRED — COMMERCIAL_DISTRIBUTION_NOT_AUTHORIZED`
      (note: removed from working-tree assets, still present in git commit
      `571ba33`).
- [ ] **Classical Reciters (EveryAyah / Quran Foundation API):**
      Remain gated fail-closed (`AudioLicensingException`) until written
      master-recording redistribution agreements are obtained.

---

## 3. Brand & Scholarly Review

- [ ] **Trademark Registration Assessment:** Evaluate whether to register the
      **NOOR | نور** name/logo in target jurisdictions (`BRANDING.md`).
- [ ] **Scholarly Fiqh Review (`RSK-RELIG-03`):** Obtain formal review from a
      recognized Islamic scholarly authority on worship habit tracking / pause
      mode terminology (`DailyWorshipCard`).
