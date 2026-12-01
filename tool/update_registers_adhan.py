import re

# 1. Update licenses/THIRD_PARTY_NOTICES.md
notices_path = r'C:\noor3\noor-flutter-scaffold-fixed\noor\licenses\THIRD_PARTY_NOTICES.md'
with open(notices_path, 'r', encoding='utf-8') as f:
    notices_content = f.read()

target_notices = """- **Product Policy Decision:**
  1. Zero Adhan audio recordings are bundled into the APK binary or enabled in the UI.
  2. The prayer-time Adhan audio feature remains strictly disabled fail-closed (`adhanAudioProvider` state = `false`) with an explicit user explanation badge ("موقوف مؤقتًا لحين توثيق حقوق تسجيل الأذان").
  3. The Fajr alarm continues to use the device's system alarm tone picker and native ringtone manager, which are completely separate and free of copyright encumbrance.
  4. Unblocking path: Requires either (Option A) in-house commissioned studio recording with full Work-Made-For-Hire assignment, (Option B) bilateral written institutional license with an Islamic authority, or (Option C) user bring-your-own-audio on device."""

replacement_notices = """- **Product Policy & On-Device Bring-Your-Own-Audio Implementation:**
  1. **Zero Bundled Third-Party Audio:** Zero Adhan audio recordings are bundled into the APK binary or hosted/distributed by NOOR.
  2. **Bring-Your-Own-Audio (Local-First On-Device Model):** Implemented via Android Storage Access Framework (SAF) through `AdhanAudioCard` and `AdhanAudioNotifier`. The user may configure a personal audio file from their own device, copied into private sandboxed app storage (`context.filesDir/user_custom_adhan.mp3`).
  3. **Zero Telemetry / Zero Upload:** All audio processing, storage, and playback remain 100% on-device. No audio bytes or metadata are uploaded, synced, or shared externally.
  4. **Legal Theory:** Functions purely as a local media player tool under statutory private copying and personal non-commercial use exceptions. NOOR does not reproduce, host, or distribute any copyrighted sound recording.
  5. **Fajr Alarm Independence:** The Fajr alarm continues to use the native system alarm tone picker and ringtone manager, ensuring complete independence from proprietary recordings.
  6. **Parallel Formal Licensing & Commissioning Track:** Formal outreach letters to sovereign broadcasters (SBA, Haramain Authority, ERTU) and a comprehensive Work-Made-For-Hire commissioning package are prepared and maintained for future institutional or commissioned recordings."""

if target_notices in notices_content:
    notices_content = notices_content.replace(target_notices, replacement_notices, 1)
    with open(notices_path, 'w', encoding='utf-8') as f:
        f.write(notices_content)
    print("UPDATED THIRD_PARTY_NOTICES")
else:
    print("TARGET NOT FOUND IN THIRD_PARTY_NOTICES")

# 2. Update docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md
register_path = r'C:\noor3\noor-flutter-scaffold-fixed\noor\docs\audit\NOOR_CONTENT_AND_LICENSE_REGISTER.md'
with open(register_path, 'r', encoding='utf-8') as f:
    register_content = f.read()

target_reg = "| **Candidate Adhan Audio Recordings (7 Candidates Audited)** |"

new_table_row = """| **User-Provided On-Device Adhan Audio (`adhan_audio_card.dart` / `AdhanAudioNotifier`)** | Prayer-Time Adhan Audio Playback | Local Device Storage (Android Storage Access Framework) | End User (Private Personal File) | Private Personal Use / Fair Use / Statutory Private Copying | Bundling: 0 files.<br>Local Playback: **Allowed (On-Device Sandbox)**. | Yes (`AdhanAudioCard`, Settings & Provenance) | **`CLEARED — LOCAL ON-DEVICE USER ARCHITECTURE`** | 100% on-device Bring-Your-Own-Audio model. User chooses personal audio file via SAF; file is stored in private internal app storage (`context.filesDir/user_custom_adhan.mp3`) with zero network transfer, zero upload, and zero telemetry. Third-party candidate recordings remain strictly excluded from APK binary. |
"""

if target_reg in register_content and "User-Provided On-Device Adhan Audio" not in register_content:
    register_content = register_content.replace(target_reg, new_table_row + target_reg, 1)
    with open(register_path, 'w', encoding='utf-8') as f:
        f.write(register_content)
    print("UPDATED NOOR_CONTENT_AND_LICENSE_REGISTER")
else:
    print("NOOR_CONTENT_AND_LICENSE_REGISTER ALREADY UPDATED OR TARGET NOT FOUND")
