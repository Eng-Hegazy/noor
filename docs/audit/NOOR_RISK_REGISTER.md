# NOOR — Comprehensive Product & Architectural Risk Register

**Date:** October 15, 2026  
**Auditor:** Senior Flutter Architect, Islamic Digital-Product Researcher & Product Strategist  
**Classification:** Product Integrity, Security, Legal & Operational Risk Ledger  
**Scope:** Complete lifecycle risks across data safety, religious accuracy, licensing, alarm reliability, privacy, and platform compatibility  

---

## 1. Risk Evaluation Matrix

Risks are categorized across 7 core vectors and assigned Severity and Likelihood ratings based on objective software engineering and legal criteria:

| Severity Level | Definition |
| :--- | :--- |
| **Critical** | Potential user data loss, religious scripture corruption, severe store policy rejection, legal copyright infringement, or total failure of critical daily worship alarms. |
| **High** | Feature degradation, high battery drain, unhandled edge cases in prayer times, or performance lag on lower-end devices. |
| **Medium** | Minor UX inconsistencies, non-critical styling anomalies, or transient caching issues. |
| **Low** | Cosmetic flaws or low-frequency edge cases with immediate workarounds. |

---

## 2. Risk Ledger

| Risk ID | Category | Risk Description | Severity | Likelihood | Potential Impact | Mitigation Strategy | Validation Method |
| :--- | :--- | :--- | :---: | :---: | :--- | :--- | :--- |
| **RSK-DATA-01** | **Data Safety** | **Storage Fragmentation (SQLite vs SharedPreferences):** Worship records and Khatmah plans reside in `SharedPreferences`, while bookmarks and settings live in Drift SQLite. | **High** | **High** | Single transactional backup is impossible. App uninstall or clearing cache desynchronizes state. | Consolidate all user tables into Drift SQLite Schema Version 2. Migrate legacy SharedPreferences keys on launch. | Automated Drift migration test (`migration_001_to_002_test.dart`). |
| **RSK-DATA-02** | **Data Safety** | **Database Seed Replacement Destructiveness:** If `DatabaseInstaller` updates the bundled `noor.sqlite` without careful separation, user bookmarks and settings could be overwritten. | **Critical** | **Low** (Current check protects file, but prevents updates) | Total loss of user's personal bookmarks, reading progress, and notes. | Maintain strict separation between immutable seed tables (`QuranAyahs`) and user tables (`Bookmarks`). Never re-copy `noor.sqlite` over an existing file. | `database_installer_test.dart` non-destructive installation assertions. |
| **RSK-DATA-03** | **Data Safety** | **Database Corruption on Crash / Power Loss:** Unexpected device power cut during SQLite write could corrupt database file. | **High** | **Low** | App fails to launch or crashes with SQLite exception. | Enforce Write-Ahead Logging (`PRAGMA journal_mode = WAL;`) and fail-closed transaction rollbacks. Provide database repair/recovery fallback. | Simulating kill during write operation; verify WAL recovery on restart. |
| **RSK-LEGAL-01** | **Legal & Content** | **Audio Reciter Copyright (Sheikh Mishary Alafasy):** Mishary Alafasy is a living reciter whose commercial audio rights are actively managed by regional labels. | **High** | **Medium** | Copyright takedown notice on Google Play / App Store; potential legal demand from rights-holders. | Remove Mishary Alafasy from initial release scope or obtain formal written distribution license. Rely exclusively on verified public heritage recitations (Al-Husary). | IP audit review; verify 0 proprietary audio files in APK. |
| **RSK-LEGAL-02** | **Legal & Content** | **Third-Party CDN Downtime & Bandwidth (EveryAyah):** Streaming and downloading depend on `everyayah.com` without a guaranteed SLA or written contract. | **Medium** | **Medium** | Recitations fail to download or stream if community CDN experiences rate limits, DDoS, or server downtime. | Implement offline-first caching, download progress indicators, graceful error retry, and alternate fallback mirrors. | Mock network outage test; verify app displays clear "Network Unavailable" notice without crashing. |
| **RSK-LEGAL-03** | **Legal & Content** | **Pickthall Translation Public Domain Scope:** Marmaduke Pickthall (1930) is public domain in Life+70 nations, but unresolved in Life+100 jurisdictions (notably Mexico). | **Medium** | **Low** | Technical copyright infringement claim if distributed in Mexico. | Document documented geographic scope in release metadata; exclude Mexico from store distribution listings. | Store listing console geo-targeting audit. |
| **RSK-RELIG-01** | **Religious Integrity** | **Arabic Quran Text Corruption:** Accidental text mutation, formatting truncation, or typographical distortion during rendering or search. | **Critical** | **Very Low** | Extreme religious offense, loss of community trust, theological invalidity. | Lock Tanzil text with SHA-256 hash. Enforce read-only database permissions. Prohibit runtime text mutation. Render only with verified Amiri fonts. | Automated SHA-256 integrity verification test in CI pipeline. |
| **RSK-RELIG-02** | **Religious Integrity** | **Unauthenticated Hadith Grading:** Displaying weak (*da'if*) or fabricated (*mawdu'*) Hadith without scholarly grading attribution. | **High** | **Low** | Misleading believers regarding prophetic Sunnah. | Enforce 5-stage verification gate: only import from canonical collections (Bukhari, Muslim, Tirmidhi, Abu Dawood) with explicit book/number citations and verified grading. | Theological review ledger check prior to packaging. |
| **RSK-ALARM-01** | **Prayer Reliability** | **Aggressive OEM Battery Optimization Killing Alarms:** Xiaomi (MIUI/HyperOS), Huawei (EMUI), and Samsung (OneUI) kill background tasks aggressively. | **Critical** | **High** | Worshippers miss Fajr prayer due to silenced alarms. Severe user frustration. | Schedule using `AndroidScheduleMode.exactAllowWhileIdle`. Provide in-app battery optimization diagnostic guide linking to `dontkillmyapp.com` settings. | Physical device verification on Samsung and Xiaomi devices across 12-hour overnight sleep. |
| **RSK-ALARM-02** | **Prayer Reliability** | **Device Reboot Wiping Alarms:** Alarms scheduled in Android AlarmManager are cleared when a phone reboots or powers off. | **Critical** | **High** | All future prayer notifications and alarms are lost until the user manually opens NOOR again. | Implement `ScheduledNotificationBootReceiver` listening for `ACTION_BOOT_COMPLETED` and `MY_PACKAGE_REPLACED` to immediately reschedule rolling 7-day prayer alarms. | Reboot emulator (`adb reboot`); verify scheduled alarms are restored in `dumpsys alarm`. |
| **RSK-STORE-01** | **Platform & Store** | **Google Play Policy Rejection for `USE_EXACT_ALARM`:** Google Play restricts `USE_EXACT_ALARM` to dedicated alarm clock and timer apps. General apps face rejection. | **Critical** | **High** | App submission rejected by Google Play Store review team. | Remove `USE_EXACT_ALARM` from `AndroidManifest.xml`. Use `SCHEDULE_EXACT_ALARM` and guide users to grant alarm permission via `ACTION_REQUEST_SCHEDULE_EXACT_ALARM` if required. | Pre-launch Google Play Developer Console policy compliance check. |
| **RSK-SEC-01** | **Security & Privacy** | **Cleartext HTTP Traffic Allowed:** `android:usesCleartextTraffic="true"` is declared in `AndroidManifest.xml`. | **High** | **Medium** | Man-in-the-middle (MITM) attacks if audio or data is fetched over unencrypted HTTP. | Set `android:usesCleartextTraffic="false"`. Enforce strict HTTPS for all CDN and network endpoints. | Static manifest scan and network security config check. |
| **RSK-PERF-01** | **Performance** | **Full-Text Ayah Search Lag on Low-End Hardware:** Running SQL `LIKE %query%` across 6,236 Ayat on budget devices with slow eMMC storage causes UI thread stutter. | **Medium** | **Medium** | Noticeable frame drops and typing latency in Quran Search. | Implement SQLite FTS5 (Full-Text Search) virtual table with diacritic normalization and tokenization. Run search off the main UI isolate. | Performance benchmark on low-end device (2GB RAM). |
| **RSK-UX-01** | **UX & Navigation** | **Standalone Qibla Route Using Makkah Coordinates:** Navigating to `/qibla` uses default Makkah coordinates instead of user GPS/manual city. | **High** | **100% (Confirmed Defect)** | User receives completely false Qibla direction when opening Qibla from standalone route. | Refactor `QiblaHomeScreen` to consume `userLocationProvider`. | Automated widget test asserting bearing matches active user coordinates. |
| **RSK-TEST-01** | **QA & Maintainability** | **Brittle Date-Dependent Automated Test Failures:** `home_screen_test.dart` asserts hardcoded strings against dynamically rotating daily Sunnah content. | **High** | **100% (Active Defect)** | CI/CD test suite fails (currently 2/133 tests failing). Blocks release gate. | Inject fixed-date repository in test `ProviderScope` or assert dynamically on daily item text. | Run `flutter test --no-pub` and achieve 133/133 passing tests. |

---

## 3. High-Priority Mitigation Roadmap

The top 5 critical risks identified in this register are mapped directly into **Phase 0** and **Phase 1** of the Master Roadmap:

1. **`RSK-TEST-01` & `RSK-UX-01` (Active Code Defects):**  
   Addressed immediately in **Phase 0 Work Packages WP-0.1 and WP-0.2**.
2. **`RSK-STORE-01` & `RSK-SEC-01` (Store Policy & Security):**  
   Addressed immediately in **Phase 0 Work Package WP-0.3** (Manifest compliance).
3. **`RSK-DATA-01` & `RSK-DATA-02` (Storage Consolidation & Migration):**  
   Addressed in **Phase 1 Work Packages WP-1.1 and WP-1.2** (Drift Schema Version 2).
4. **`RSK-ALARM-01` & `RSK-ALARM-02` (Alarm Reliability & Doze Mode):**  
   Addressed in **Phase 2 Work Package WP-2.1** (Boot recovery and battery optimization diagnostics).
5. **`RSK-LEGAL-01` & `RSK-LEGAL-02` (Audio Licensing & CDN Fallback):**  
   Addressed in **Phase 3 Work Package WP-3.2** (Resilient download manager and cleared reciter scope).
