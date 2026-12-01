# NOOR | نور — Final Test & Quality Report

**Date:** December 2, 2026  
**Environment:** Flutter `3.47.5` (stable) • Dart `3.13.4` • Android `compileSdk = 36`, `targetSdk = 36`

---

## 1. Summary Metrics (Latest Verified Run)

| Check | Command | Result | Status |
| :--- | :--- | :--- | :--- |
| **Dependencies** | `flutter pub get` | Exit Code 0 | **`VERIFIED`** |
| **Static Analysis** | `flutter analyze` | **0 issues found** (0 errors, 0 warnings, 0 infos) | **`VERIFIED`** |
| **Automated Tests** | `flutter test --no-pub` | **554 passed, 1 failed, 0 skipped** (555 total) | **`WARNING`** |
| **Release Licensing Gate** | `dart run tool/licensing/validate_release_licensing.dart --mode=release` | **PASSED** (Exit Code 0) | **`VERIFIED`** |
| **Code Formatting** | `dart format --output=none --set-exit-if-changed lib test` | **204 of 242 files** differ from `dart format` | **`WARNING`** |

---

## 2. Root Causes & Fixes Applied (Before -> After)

1. **CI Static Analysis Failure on Clean Checkout (`7535ee6`) — `[FIXED]`**
   - **Root Cause:** `pubspec.yaml` listed `- assets/audio/`, while `assets/audio/` is excluded from Git pending audio rights clearance. On `ubuntu-latest` CI, `flutter analyze` failed on the missing asset directory.
   - **Fix:** Removed `- assets/audio/` from `pubspec.yaml` (0 references in `lib/` or `test/`; local `assets/audio/` files on disk were not deleted).

2. **`test/features/onboarding/onboarding_startup_test.dart` (3 failures: #2, #4, #5) — `[FIXED]`**
   - **Root Cause:** `SettingsNotifier.setLanguage()` invokes `notificationPreferencesProvider.notifier.syncSchedule()`, which called `LocalNotificationService.cancelAll()` and `RealAlarmBridge.cancelAll()` over unmocked `MethodChannel`s (`dexterous.com/flutter/local_notifications` and `org.noor.noor/alarm`), throwing `MissingPluginException` before `context.go('/home')` completed.
   - **Fix:** Registered mock `MethodChannel` handlers in `setUp`/`tearDown` and awaited async microtask completion (`tester.runAsync`) after tapping Continue. All **6/6** tests in `onboarding_startup_test.dart` now pass.

3. **`test/features/quran/quran_reading_modes_test.dart` (1 failure: #5) — `[FIXED]`**
   - **Root Cause:** Test #5 verifies the continuous-Surah audio dialog (`'تلاوة السورة المتصلة'`), which is only shown when `currentReciter.supportsAyahPlayback == false`. After `DefaultAudioProvider.allClearedReciters` was updated to include reciters with `supportsAyahPlayback: true`, `_buildTestApp` no longer used a continuous-Surah reciter.
   - **Fix:** Overrode `audioProvider` in `_buildTestApp` with `DefaultAudioProvider(clearedReciters: const [DefaultAudioProvider.anasAdamReciter])`. All **7/7** tests in `quran_reading_modes_test.dart` now pass.

4. **Remaining Failure (`test/services/audio/kfgqpc_audio_catalog_test.dart:119`) — `[UNCONFIRMED / NOT WEAKENED]`**
   - **Root Cause:** `lib/services/audio/kfgqpc_audio_catalog.dart` sets `isLicenseVerified: true` on all 12 KFGQPC candidates (reflecting the KFGQPC public-use grant in `licenses/content-sources.json`), whereas `kfgqpc_audio_catalog_test.dart:119` still asserts `expect(r.isLicenseVerified, isFalse);`.
   - **Action Taken:** Preserved the test assertion unchanged (per the rule against weakening test expectations) and flagged it in `NOOR_LICENSE_LEGAL_REVIEW_NOTES.md` for maintainer/legal confirmation.
