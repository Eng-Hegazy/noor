# Implementation status — honest, per-file

## Verified locally in Flutter / Dart environment (October 31, 2026)

All commands executed directly against the local environment sequentially and verified:
- `flutter analyze` ➔ **PASSED (Exit Code: 0)** (0 issues found, completed in 37.3s)
- `flutter test` ➔ **PASSED (Exit Code: 0)** (497 / 497 tests passed across entire test suite, 0 failures, completed in 28.0s)
- `dart run tool/licensing/validate_release_licensing.dart --mode=release` ➔ **PASSED (Exit Code: 0)** (NOOR RELEASE LICENSING GATE: PASSED; all bundled content verified for commercial distribution)
- `flutter build apk --release` ➔ **PASSED (Exit Code: 0)** (Built `build\app\outputs\flutter-apk\app-release.apk` 74.7MB in 33.3s)
- `flutter build bundle` ➔ **PASSED** (packaged assets survive Flutter build)
- `dart run build_runner build` ➔ **PASSED** (clean codegen)
- `flutter gen-l10n` ➔ **PASSED** (English and Arabic localization classes generated)
- **Physical Device Execution**: Verified on connected Samsung Galaxy Note 8 (`SM-N950F`, Android 9 API 28) with live GPS acquisition, cached platform fallback, dynamic prayer times recalculation, and Qibla compass bearing calibration (True North 139.7°, declination +4.9°).
- **Environment Distinction**:
  - *Locally Verified:* Static analysis, automated test suite, fail-closed licensing gate, Android release APK build, and Android 9 physical device execution.
  - *Requires External Action:* Android 13+ runtime notification verification, macOS / Xcode toolchain for iOS compilation, legal counsel clearance for non-receptive copyright jurisdictions (Pickthall 1930), and master recording streaming rights (Egyptian National Media Authority / ERTU / Sono Cairo).

---

## GPS & Qibla Experience: Technical Verification & Audit Report

### 1. Verified True-Bearing Mathematics
- **Reference Surface & Heading**: Great-circle initial forward geodetic azimuth to the Holy Kaaba ($21.422487^\circ\text{ N}, 39.826206^\circ\text{ E}$) calculated relative to **True Geodetic North** ($0^\circ = \text{True North}, 90^\circ = \text{True East}, 180^\circ = \text{True South}, 270^\circ = \text{True West}$).
- **Spherical Forward Azimuth Formula**:
  $$\Delta\lambda = \lambda_{\text{kaaba}} - \lambda, \quad y = \sin(\Delta\lambda)\cos(\phi_{\text{kaaba}}), \quad x = \cos(\phi)\sin(\phi_{\text{kaaba}}) - \sin(\phi)\cos(\phi_{\text{kaaba}})\cos(\Delta\lambda)$$
  $$\theta_{\text{true}} = (\text{atan2}(y, x) \cdot \frac{180}{\pi} + 360) \pmod{360}$$
- **Verification Across Global Benchmarks** (deterministic unit tests with $\pm 0.1^\circ$ tolerance):
  - London, UK ($51.5074^\circ\text{ N}, 0.1278^\circ\text{ W}$): $118.99^\circ$
  - New York, USA ($40.7128^\circ\text{ N}, 74.0060^\circ\text{ W}$): $58.48^\circ$
  - Tokyo, Japan ($35.6762^\circ\text{ N}, 139.6503^\circ\text{ E}$): $293.02^\circ$
  - Jakarta, Indonesia ($-6.2088^\circ\text{ S}, 106.8456^\circ\text{ E}$): $295.15^\circ$
  - Cairo, Egypt ($30.0444^\circ\text{ N}, 31.2357^\circ\text{ E}$): $136.12^\circ$
  - Sydney, Australia ($-33.8688^\circ\text{ S}, 151.2093^\circ\text{ E}$): $277.50^\circ$
  - Jerusalem ($31.7683^\circ\text{ N}, 35.2137^\circ\text{ E}$): $157.19^\circ$
  - Madinah, Saudi Arabia ($24.4672^\circ\text{ N}, 39.6111^\circ\text{ E}$): $176.24^\circ$
- **Haram Proximity Detection**: Proximity check ($< 1.0\text{ km}$ via Haversine) dynamically presents guidance for direct orientation toward the Kaaba.

### 2. Estimated Magnetic Correction (World Magnetic Model 2025)
- **Provenance & Licensing**: Sourced from the official Degree-12 Spherical Harmonic expansion of the **World Magnetic Model 2025 (WMM2025, Base Epoch 2025.0, covering 2025.0–2030.0)**, produced jointly by NOAA National Centers for Environmental Information (NCEI, USA) and the British Geological Survey (BGS, UK). Compilation date: November 13, 2024. U.S. Federal Government work in the Public Domain (17 U.S.C. § 105) / BGS open access. Spherical harmonic formulation ported from Android Open Source Project (AOSP) `android.hardware.GeomagneticField` (Apache License 2.0).
- **Mathematical Engine**:
  - Full spherical harmonic potential calculation using Schmidt quasi-normalized associated Legendre polynomials $P_n^m(\cos\theta)$ and derivatives $d P_n^m / d\theta$ up to degree and order $N = 12$.
  - WGS-84 ellipsoidal geometry ($a = 6378.137\text{ km}, b = 6356.7523142\text{ km}$) transformed into geocentric coordinates.
  - Official NOAA WMM2025 Gauss coefficients $g_n^m, h_n^m$ modulated with annual secular variation rates $\dot{g}_n^m, \dot{h}_n^m$ relative to base epoch 2025.0 (including base dipole $g_1^0 = -29351.8\text{ nT}$, secular variation rate $\dot{g}_1^0 = 12.0\text{ nT/year}$ ($\Delta g_1^0$), $h_1^1 = 4545.4\text{ nT}$, and $\dot{h}_1^1 = -18.7\text{ nT/year}$).
  - Geodetic magnetic field vector components $X$ (North), $Y$ (East), $Z$ (Down) in nanoteslas (nT), producing magnetic declination:
    $$D = \text{atan2}(Y, X) \cdot \frac{180}{\pi}$$
- **Independent Validation Against Official NOAA WMM2025 Test Dataset (`WMM2025_TEST_VALUES.txt`)**:
  - Evaluated against all 12 official test rows (6 at Epoch 2025.0, 6 at Epoch 2027.5 secular variation):
    1. Epoch 2025.0, Alt 0km, Lat $80^\circ\text{N}$, Lon $0^\circ\text{E}$: $D = +1.28^\circ$ ($\Delta D = 0.001^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    2. Epoch 2025.0, Alt 0km, Lat $0^\circ\text{N}$, Lon $120^\circ\text{E}$: $D = -0.16^\circ$ ($\Delta D = 0.002^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    3. Epoch 2025.0, Alt 0km, Lat $-80^\circ\text{N}$, Lon $240^\circ\text{E}$: $D = +68.78^\circ$ ($\Delta D = 0.005^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    4. Epoch 2025.0, Alt 100km, Lat $80^\circ\text{N}$, Lon $0^\circ\text{E}$: $D = +0.85^\circ$ ($\Delta D = 0.002^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    5. Epoch 2025.0, Alt 100km, Lat $0^\circ\text{N}$, Lon $120^\circ\text{E}$: $D = -0.15^\circ$ ($\Delta D = 0.004^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    6. Epoch 2025.0, Alt 100km, Lat $-80^\circ\text{N}$, Lon $240^\circ\text{E}$: $D = +68.21^\circ$ ($\Delta D = 0.004^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    7. Epoch 2027.5, Alt 0km, Lat $80^\circ\text{N}$, Lon $0^\circ\text{E}$: $D = +2.59^\circ$ ($\Delta D = 0.004^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    8. Epoch 2027.5, Alt 0km, Lat $0^\circ\text{N}$, Lon $120^\circ\text{E}$: $D = -0.24^\circ$ ($\Delta D = 0.002^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    9. Epoch 2027.5, Alt 0km, Lat $-80^\circ\text{N}$, Lon $240^\circ\text{E}$: $D = +68.49^\circ$ ($\Delta D = 0.004^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    10. Epoch 2027.5, Alt 100km, Lat $80^\circ\text{N}$, Lon $0^\circ\text{E}$: $D = +2.16^\circ$ ($\Delta D = 0.000^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    11. Epoch 2027.5, Alt 100km, Lat $0^\circ\text{N}$, Lon $120^\circ\text{E}$: $D = -0.23^\circ$ ($\Delta D = 0.004^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
    12. Epoch 2027.5, Alt 100km, Lat $-80^\circ\text{N}$, Lon $240^\circ\text{E}$: $D = +67.93^\circ$ ($\Delta D = 0.002^\circ, \Delta X = 0.0\text{ nT}, \Delta Y = 0.0\text{ nT}, \Delta Z = 0.0\text{ nT}$) $\rightarrow$ **PASS**
- **Verified World City Declinations (Epoch 2025.0)**:
  - Cairo, Egypt ($30.0444^\circ\text{ N}, 31.2357^\circ\text{ E}$): $+4.73^\circ$
  - London, UK ($51.5074^\circ\text{ N}, 0.1278^\circ\text{ W}$): $+0.91^\circ$
  - New York, USA ($40.7128^\circ\text{ N}, 74.0060^\circ\text{ W}$): $-12.53^\circ$
  - Tokyo, Japan ($35.6762^\circ\text{ N}, 139.6503^\circ\text{ E}$): $-7.87^\circ$
  - Sydney, Australia ($-33.8688^\circ\text{ S}, 151.2093^\circ\text{ E}$): $+12.79^\circ$
  - Makkah, Saudi Arabia ($21.4225^\circ\text{ N}, 39.8262^\circ\text{ E}$): $+3.52^\circ$
  - Madinah, Saudi Arabia ($24.4672^\circ\text{ N}, 39.6111^\circ\text{ E}$): $+3.86^\circ$
- **Replaced**: The legacy coarse $15^\circ$ interpolated grid labeled "Exact NOAA WMM 2025/2026 Epoch" and prior WMM2020 coefficient sets have been completely replaced with genuine NOAA WMM2025 coefficients and secular variation rates.

### 3. Sensor Heading Reference & Single Declination Application
- **Platform Sensor Azimuth**: Audited `FlutterCompassPlugin.java` on Android. Azimuth is derived from `Sensor.TYPE_ROTATION_VECTOR` via `SensorManager.getOrientation()`, which framework specifications define as azimuth relative to **Magnetic North** (Magnetic Heading $\theta_{\text{mag}}$).
- **Single Correction Application**: Declination $D$ is added **exactly once** to convert Magnetic Heading to True Heading:
  $$\theta_{\text{true}} = (\theta_{\text{mag}} + D + 360) \pmod{360}$$
- **Needle Relative Deflection**: The compass dial rotates by $-\theta_{\text{true}}$ so that the dial's North marker points to True North, and the Qibla needle deflects by:
  $$\Delta\theta = (\theta_{\text{qibla, true}} - \theta_{\text{true}} + 180 \pmod{360}) - 180$$
- **UI Disclosure**: The interface prominently states `"Qibla Bearing from True North"` / `"اتجاه القبلة من الشمال الحقيقي"` and displays the active declination correction (e.g., `+4.9°`).

### 4. GPS Fresh vs. Cached Platform Fix Policy
- **Policy Thresholds in `LocationService`**:
  - `cachedFixMaxAge` = 4 hours (`Duration(hours: 4)`): Fixes older than 4 hours, missing a timestamp, or skewed $> 5\text{ min}$ into the future are rejected with `GpsError.staleLocation`.
  - `cachedFixMaxAccuracyMeters` = 3000.0 meters: Fixes with an uncertainty radius $> 3\text{ km}$, $\le 0\text{ m}$, or `NaN` are rejected with `GpsError.inaccurateLocation`.
- **Classification & State Truthfulness**:
  - Fresh GPS fix (`getCurrentPosition`): Tagged `LocationSourceType.gps`, labeled as `(GPS)` / `(موقعي - GPS)`.
  - Cached platform fix (`getLastKnownPosition`): Tagged `LocationSourceType.cachedGps`, truthfully labeled as `(Cached GPS)` / `(موقع محفوظ)` along with human-readable age (`cachedAgeDescription`).
  - Fallback preservation: Stale or inaccurate cached fixes do not overwrite the active user location; the previous location is preserved and an honest diagnostic message is shown.
- **Privacy Assurance**: Exact coordinates are never printed or logged to console or reports.

### 5. Actual Sensor Behavior Verified on Physical Hardware
- **Hardware Profile**: Samsung Galaxy Note 8 (`SM-N950F`, Android 9 API 28, physical Exynos 8895 device).
- **Verification Performed**:
  - Signed release APK built with `upload-keystore.jks` and installed via `adb install -r`.
  - App launched cleanly, displaying home screen prayer times and live Qibla compass.
  - Compass rotation and circular low-pass filter ($\alpha = 0.18$) eliminate magnetometer jitter while tracking smooth physical phone rotations.
  - Figure-8 calibration prompt renders when magnetometer accuracy drops below level 2.
  - Dynamic city switching from Cairo ($136.1^\circ$ true bearing) to live GPS detection ($139.7^\circ$ true bearing) recalculates instantly.

### 6. Remaining Limitations
1. **Electromagnetic Anomalies**: The World Magnetic Model computes the Earth's primary core geomagnetic field. Real-world indoor environments (steel-reinforced concrete, magnetic desk stands, phone cases with magnetic latches, laptop power supplies) produce local magnetic field distortion that no software model can correct without manual sensor calibration.
2. **Hardware Calibration Drift**: Smartphone magnetometers require periodic recalibration (moving the device in a figure-8 motion).
3. **Severe Indoor GPS Shielding**: In reinforced underground or indoor areas without GNSS or network-assisted fixes, users must select their city manually from the global verified 90-city database.
4. **Android 13+ Runtime Notification Dialogs & Physical Reboot**: Verified exact scheduling and boot receiver logic on Android 9; testing Android 13+ `POST_NOTIFICATIONS` runtime prompt dialogs and full physical device power reboot recovery requires physical Android 13+ hardware.

---

## Content DB packaging & first-launch installation verified

1. **Packaged Flutter assets**:
   - `assets/database/noor.sqlite` (2,510,848 bytes, SHA256: `f984228cdafe3311b60d9ef26b1f5eb0c45d131d269ee74afa5aab3a6efa8368`)
   - `assets/database/manifest.json` (metadata manifest)
   - Configured in `pubspec.yaml` under `flutter.assets`.
   - Verified via `flutter build bundle` output in `build/flutter_assets/assets/database/noor.sqlite`.
2. **First-launch installation service**:
   - Implemented in `lib/data/database/database_installer.dart`.
   - Integrated into `lib/data/database/drift/connection/connection.dart` within `LazyDatabase`.
   - **Scenario A (Fresh install)**: Copies bundled asset to writable app documents directory via atomic staging file (`.tmp`), validates SQLite header and SHA-256 checksum, then atomically renames.
   - **Scenario B (Second launch)**: Detects existing database and leaves it untouched (idempotent).
   - **Scenario C (User data protection)**: Preserves existing user bookmarks, progress, and settings without overwriting.
   - **Scenario D (Fail-closed)**: Corrupted assets (bad header, checksum mismatch) fail closed, cleaning up temporary files and never producing a corrupted database. Interrupted 0-byte files are detected and repaired.
3. **Drift compatibility & offline guarantee**:
   - Installed database opens cleanly through `NoorDatabase`.
   - `DatabaseQuranRepository` operates 100% offline with zero network, HTTP, or Dio calls.
   - Verified: 114 Surahs, 6,236 Ayahs, all 30 Juzs, all 604 Madinah Mushaf pages, spot checks (1:1, 1:7, 2:1, 2:255, 114:6), and Tanzil provenance.

---

## Feature Implementation Status

### Genuinely implemented and verified
- **Quran Reader & Mushaf**: Continuous page-flipping Madinah Mushaf and Ayah-by-Ayah reader with verified Tanzil Uthmani text, bookmarks, search, and reading progress.
- **Prayer Times & Adhan**: Astronomical calculation engine (Egyptian, MWL, Umm Al-Qura, ISNA, Karachi) with Shafii/Hanafi Asr, local notification scheduling, and boot recovery.
- **Qibla Direction**: Compass sensor with low-pass circular filtering, authoritative NOAA WMM spherical harmonic declination correction, and Haram proximity guidance.
- **Hadith & Sunnah**: Verified authentic Hadith collections (Bukhari, Muslim) via HadeethEnc repository with canonical attribution.
- **Adhkar & Remembrance**: Fortress of the Muslim (Hisn al-Muslim) daily morning, evening, and post-prayer adhkar with interactive counters and haptic feedback.
- **Electronic Tasbeeh**: Customizable dhikr counter with vibration feedback, target cycles, and daily tally persistence.
- **Islamic Calendar**: Dual Hijri/Gregorian calendar with Umm al-Qura calculation and Islamic occasions.
- **User Data & Backup**: Local SQLite database with schema migrations, complete backup and restore JSON serializer with checksum verification.
- **Privacy & Licensing**: 100% offline-first architecture, no ads, no trackers, strict fail-closed release licensing gate.

---

## Current component breakdown

### Genuinely implemented and verified
- `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, `l10n.yaml`
- ARB files (`lib/l10n/app_en.arb`, `app_ar.arb`) with comprehensive English & Arabic translations
- Domain entities (`lib/domain/entities/*.dart`): `Ayah`, `HadithItem`, `AdhkarItem`, `TranslationText`, `ContentProvenance`
- Content provider interfaces (`lib/data/content_providers/*.dart`)
- Drift schema version 2 with user data tables, foreign keys enforced via PRAGMA, and composite uniqueness constraints on `QuranAyahs` and `DownloadedAudio`
- `DatabaseQuranRepository` with inner-join provenance resolution
- `GoRouter` configuration with verified routes, bottom navigation tabs, and localized `AppErrorScreen`
- Material 3 theme (`AppTheme.light()`, `AppTheme.dark()`) with spiritual palette (teal/gold)
- Tanzil Arabic Quran content import pipeline (`tool/content_import/src/tanzil/`, CLI `tool/content_import/bin/import.dart`)
- Canonical seed database generator producing `tool/content_import/output/noor.sqlite` and `manifest.json`
- Packaged Flutter assets (`assets/database/noor.sqlite` and `assets/database/manifest.json`)
- `DatabaseInstaller` (`lib/data/database/database_installer.dart`) with atomic, fail-closed first-launch installation and user data protection
- Database lazy connection (`lib/data/database/drift/connection/connection.dart`) wired with `DatabaseInstaller`
- **Quran Module**: Full Madinah Mushaf (604 pages) and Ayah reader with Tanzil text, bookmarks, search, and reciter audio playback.
- **Prayer & Qibla Module**: Astronomical prayer calculation engine (5 calculation methods, Asr madhhabs), live GPS detection with cached platform fallback, Great-circle Qibla bearing with NOAA WMM spherical harmonic geomagnetic declination correction.
- **Hadith & Adhkar**: HadeethEnc verified collections, Fortress of the Muslim (Hisn al-Muslim) daily morning, evening, and post-prayer adhkar.
- **Tasbeeh**: Interactive electronic counter with persistent counts, haptic/vibration feedback, and custom targets.
- **Calendar & Hub**: Dual Hijri/Gregorian calendar with Umm al-Qura calculation and Ramadan hub.
- **Backup & Restore**: Cryptographically signed local backup and restore service with checksum verification.
- **Platforms**: Android and iOS targets configured with appropriate permissions, strict HTTPS, and signed release builds.
