# NOOR Islamic Notifications & Copywriting Standards Guide

## 1. Core Principles
1. **Dignified & Authentic Tone:**
   - Every notification must speak with reverence, warmth, and spiritual beauty.
   - Avoid generic, synthetic, robotic, or instructional AI phrases (e.g. avoid *"اضغط هنا لإيقاف المنبه"*, *"حسب التوقيت المحلي لمدينة..."*, *"صوت الأذان يرفع بواسطة الذكاء الاصطناعي"*).
   - Draw from authentic prophetic traditions (Sunnah), Quranic verses, and classical Islamic expressions (*«الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ»*, *«أَرِحْنَا بِهَا يَا بِلَالُ»*, *«حَافِظُوا عَلَى الصَّلَوَاتِ وَالصَّلَاةِ الْوُسْطَىٰ»*).

2. **Strict Locale Separation:**
   - The language of every notification and alarm action MUST match the user's active app language setting (`settings.languageCode`):
     - **Arabic (`'ar'`):** Pure, eloquent, classical Arabic with appropriate diacritics on sacred phrases. Never mix English transliterations or English words alongside Arabic in titles or bodies.
     - **English (`'en'`):** Fluent, inspiring, respectful English with clean transliteration where appropriate (*Hayya 'alas-Salah*, *Fajr*, *Dhuhr*, *Asr*, *Maghrib*, *Isha*).
   - Reschedule all notifications dynamically whenever the user updates their language in Settings.

3. **Action Button Clarity:**
   - Never use bilingual slashed labels (e.g., avoid `"إيقاف / Stop"`).
   - In Arabic mode: Use `"إيقاف"` and `"غفوة (10 د)"`.
   - In English mode: Use `"Stop"` and `"Snooze (10m)"`.

4. **Offline & Verified Audio:**
   - Bundled audio must be world-renowned, beloved reciters (Masjid al-Haram Makkah, Sheikh Abdul Basit, Sheikh Muhammad Refaat, Sheikh Mishary Alafasy).
   - Ensure 100% offline availability with zero required user downloads.
   - All bundled files must have verified clearance in `licenses/content-sources.json` and pass the release licensing gate fail-closed.
