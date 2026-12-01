# Contributing to NOOR | نور

Thank you for your interest in contributing to **NOOR | نور**, a free,
offline-first, ad-free, privacy-first Islamic application built as a charitable
community project (*Sadaqah Jariyah*).

> **Important Legal Notice:**
> NOOR's custom non-commercial license (`LICENSE-DRAFT.md`) and Contributor
> License Agreement (`CLA-DRAFT.md`) are currently **DRAFTS awaiting formal
> legal review**. Until final legal terms are approved and published, pull
> requests cannot be merged under ambiguous legal terms. You are welcome to
> open issues, report bugs, and discuss proposals in the meantime.

---

## 1. Charitable Mission & Non-Negotiable Principles

Every contribution must uphold NOOR's core principles:
- **Free & Ad-Free:** Never introduce ads, analytics, tracking SDKs, or paywalls.
- **Offline-First & Privacy-First:** Core features must work offline without
  user accounts or telemetry.
- **Zero AI (V1–V3):** Do not add LLMs, chatbots, or AI-generated religious
  content. All religious texts must be deterministic, cited, and verified.
- **Theological & Licensing Integrity:** Never alter Quranic text, Hadith text,
  or translations, and never introduce third-party media without verified
  redistribution rights.

---

## 2. Reporting Bugs

Before opening a bug report:
1. Search existing issues to avoid duplicates.
2. Check `.github/ISSUE_TEMPLATE/bug_report.md` and include:
   - Flutter & Dart versions (`flutter --version`)
   - Target platform and OS version (e.g., Android 14, iOS 17)
   - Clear reproduction steps, expected behavior, and actual behavior
   - Relevant logs (never include personal data or coordinates)

For security vulnerabilities, **do not** open a public issue. Follow `SECURITY.md`.

---

## 3. Feature Proposals

Before proposing a new feature:
1. Review `ROADMAP.md` and `docs/audit/NOOR_MASTER_ROADMAP.md`.
2. Confirm the proposal respects NOOR's Zero-AI (V1–V3), offline-first, and
   privacy commitments.
3. Open a feature request using `.github/ISSUE_TEMPLATE/feature_request.md`.

---

## 4. Pull Request Requirements

Once the final `LICENSE` and `CLA` are approved:
1. **Fork & Branch:** Create a focused branch from the target development branch.
2. **Keep Changes Scoped:** One logical change per PR; avoid unrelated edits.
3. **Static Analysis & Tests:** Run and report results for:
   ```bash
   flutter analyze
   flutter test
   dart run tool/licensing/validate_release_licensing.dart --mode=release
   ```
4. **Documentation:** Update relevant documentation if behavior, routes, or
   settings change.
5. **Attribution:** Preserve all existing copyright headers and third-party
   notices. Add your attribution accurately in commits.

---

## 5. Third-Party Asset Restrictions

**Strict Rule:** Do **not** include third-party fonts, Quran translations,
Hadith texts, audio recordings (recitations or Adhan), images, or icons in a
pull request unless:
1. The asset has an explicit, verifiable license compatible with NOOR's
   distribution;
2. Full provenance (author, source URL, license, SHA-256) is documented in
   `licenses/content-sources.json` and `licenses/THIRD_PARTY_NOTICES.md`; and
3. `dart run tool/licensing/validate_release_licensing.dart --mode=release`
   passes.

---

## 6. Code of Conduct

All participants are expected to follow `CODE_OF_CONDUCT.md`.
