# Privacy Architecture & Policy — NOOR | نور

**Last Verified Against Codebase:** December 2026

NOOR | نور is designed around **local-first privacy**: worship, Quran reading,
and prayer tracking belong solely to the user. Every claim below has been
verified against the actual Flutter, Android, and iOS implementation.

---

## 1. Data Collection & Accounts

- **No Mandatory Accounts:** NOOR has no login, registration, or user account
  system.
- **No Analytics or Ad SDKs:** `pubspec.yaml` contains **zero** advertising
  SDKs, Firebase Analytics, Crashlytics, or third-party telemetry libraries.
- **No Personal Data Collection:** NOOR does not collect or transmit names,
  email addresses, phone numbers, or device identifiers.

---

## 2. Device Permissions & Why They Are Requested

### Android (`android/app/src/main/AndroidManifest.xml`)
- `ACCESS_FINE_LOCATION` & `ACCESS_COARSE_LOCATION`: Used **ephemerally and
  locally on-device** via `geolocator` (`LocationService`) to calculate local
  prayer times and Qibla bearing. Coordinates are never transmitted to any
  external server or logged in release output. Users may also select a city
  manually from the built-in offline city database (`CityDatabase`).
- `POST_NOTIFICATIONS` & `SCHEDULE_EXACT_ALARM`: Used strictly for **local**
  prayer time notifications and the Fajr alarm via
  `flutter_local_notifications` and `AlarmPlaybackService`. No remote push
  notification server is used.
- `RECEIVE_BOOT_COMPLETED`: Used to reschedule local prayer notifications and
  alarms after device reboot (`AlarmBootReceiver`,
  `ScheduledNotificationBootReceiver`).
- `VIBRATE`: Used for tactile Tasbeeh / Adhkar counter feedback and alarms.
- `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`: Used
  by `audio_service` and `AlarmPlaybackService` for background audio and Fajr
  alarm playback.
- `INTERNET` & `ACCESS_NETWORK_STATE`: Used **only** for optional online Quran
  audio streaming and on-demand recitation downloads. Core features (Quran
  text, translations, prayer times, Qibla, Hadith, Adhkar, Tasbeeh, Calendar,
  Worship tracking) operate 100% offline.

### iOS (`ios/Runner/Info.plist`)
- `NSLocationWhenInUseUsageDescription`: *"NOOR uses your location to
  calculate accurate local prayer times and Qibla direction on your device."*

---

## 3. Network Activity Verification

- **Cleartext HTTP Blocked:** `android:usesCleartextTraffic="false"` is
  enforced in `AndroidManifest.xml`.
- **Core App Offline:** `DatabaseQuranRepository`, `PrayerTimeService`
  (`adhan_dart`), `GeomagneticService` (NOAA WMM2025 spherical harmonics),
  `HadithRepository`, `HadeethEncRepository`, `Adhkar`, and `HijriCalendarService`
  perform **zero** network calls.
- **Optional Audio Streaming/Download:** When a user chooses to stream or
  download a recitation for offline playback (`DefaultAudioProvider`), `dio` /
  `just_audio` fetches audio from HTTPS Wikimedia Commons URLs
  (`upload.wikimedia.org`) for the cleared CC BY-SA 4.0 reciter (Qari Anas Adam).
  Unverified third-party reciter endpoints (EveryAyah, Quran Foundation API) are
  gated fail-closed (`AudioLicensingException`) and do not make network calls.

---

## 4. Local Data Storage & User-Controlled Backups

- **On-Device Persistence:** Bookmarks, reading progress, Khatmah plans, daily
  worship records, Qada counts, personal habits, fasting records, notes, and
  settings are stored locally in Drift SQLite (`noor.sqlite`), `SharedPreferences`,
  and `flutter_secure_storage`.
- **Backup & Restore:** `BackupFileService` / `BackupRestoreService` export and
  import local JSON backups via Android Storage Access Framework
  (`ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT`) and iOS
  `UIDocumentPickerViewController` without broad storage permissions or cloud
  sync.

---

## 5. Contact

For privacy questions: `appnoorsupport@gmail.com`
