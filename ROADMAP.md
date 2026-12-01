# NOOR | نور — Product Roadmap

NOOR follows a phased, **strictly Zero-AI (V1–V3)** roadmap focused on
religious accuracy, offline reliability, privacy, and accessibility.

For the full engineering audit and historical work packages, see
[docs/audit/NOOR_MASTER_ROADMAP.md](docs/audit/NOOR_MASTER_ROADMAP.md).

---

## Roadmap Status Summary

| Phase | Scope | Status |
| :--- | :--- | :--- |
| **Phase 0** | Baseline stabilization, `SCHEDULE_EXACT_ALARM` compliance, HTTPS enforcement, `/qibla` location fix | **Implemented** |
| **Phase 1** | Drift Schema v2 migration, seed/user data separation, atomic JSON backup & restore | **Implemented** |
| **Phase 2** | Background alarm hardening, boot/timezone recovery, worship pause mode, persistent Adhkar counters | **Implemented** (Scholarly review pending on worship pause terminology) |
| **Phase 3** | Diacritic-insensitive Quran search, resumable audio downloads, deterministic Hifz mode, Mushaf view | **Implemented** (Audio limited to verified CC BY-SA 4.0 reciter; other reciters gated) |
| **Phase 4** | Forty Hadith (An-Nawawi), HadeethEnc Supplications, 99 Names of Allah, Ruqyah, Sharing Studio, Ramadan Hub, Good Deeds | **Implemented** |
| **Phase 5** | Native Android Prayer Times AppWidget (`PrayerAppWidgetProvider`), store release hardening | **Partially Implemented** (Android AppWidget implemented; iOS WidgetKit planned; Android 13+ & iOS release QA pending) |

---

## V1–V3 Architectural Boundaries

- **No AI in V1–V3:** NOOR intentionally excludes LLMs, chatbots, and AI APIs
  due to cost, offline-first requirements, and theological accuracy guarantees.
- **No Monetization / No Ads:** Permanently free and ad-free.
- **Audio Expansion (Planned):** Additional classical reciters will only be
  enabled if formal written redistribution / master-recording clearances are
  obtained.
- **Additional Languages (Planned):** Currently supports Arabic (`ar`) and
  English (`en`); additional UI languages and cleared Quran translations are
  planned for community contribution once licensing is finalized.
