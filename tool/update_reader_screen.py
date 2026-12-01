with open('lib/features/quran/presentation/screens/quran_reader_screen.dart', 'r', encoding='utf-8') as f:
    c = f.read()

# Ensure import of AnasAdamCatalog
if 'anas_adam_catalog.dart' not in c:
    c = c.replace(
        "import '../../../../services/audio/default_audio_provider.dart';",
        "import '../../../../services/audio/default_audio_provider.dart';\nimport '../../../../services/audio/anas_adam_catalog.dart';"
    )

# 1. orElse reciter fallback
c = c.replace(
    'orElse: () => DefaultAudioProvider.aaqibAzeezReciter,',
    'orElse: () => DefaultAudioProvider.anasAdamReciter,'
)

# 2. Subtitle licensed audio
old_sub = """                      subtitle: Text(
                        ref.watch(quranAudioControllerProvider).reciterId == 'aaqib_azeez_cc0'
                            ? (isArabic
                                ? 'تسجيل مرخص بصوت عاقب عزيز (${DefaultAudioProvider.aaqibAzeezReciter.getSurahLicense(ayah.surahNumber)})'
                                : 'Verified licensed audio by Aaqib Azeez (${DefaultAudioProvider.aaqibAzeezReciter.getSurahLicense(ayah.surahNumber)})')
                            : (isArabic
                                ? 'بصوت ${ref.watch(quranAudioControllerProvider).reciterNameArabic}'
                                : 'Recited by ${ref.watch(quranAudioControllerProvider).reciterName}'),"""

new_sub = """                      subtitle: Text(
                        ref.watch(quranAudioControllerProvider).reciterId == AnasAdamCatalog.reciterId
                            ? (isArabic
                                ? 'تسجيل مرخص بصوت أنس آدم (CC BY-SA 4.0)'
                                : 'Verified licensed audio by Anasskoko (CC BY-SA 4.0)')
                            : (isArabic
                                ? 'بصوت ${ref.watch(quranAudioControllerProvider).reciterNameArabic}'
                                : 'Recited by ${ref.watch(quranAudioControllerProvider).reciterName}'),"""

if old_sub in c:
    c = c.replace(old_sub, new_sub)
elif old_sub.replace('\n', '\r\n') in c:
    c = c.replace(old_sub.replace('\n', '\r\n'), new_sub.replace('\n', '\r\n'))

# 3. isFullSurahOnlyReciter
c = c.replace(
    "final isFullSurahOnlyReciter = audioState.reciterId == 'aaqib_azeez_cc0' ||\n                audioState.reciterId == 'anas_adam_cc_by_sa';",
    "final isFullSurahOnlyReciter = audioState.reciterId == AnasAdamCatalog.reciterId;"
)
c = c.replace(
    "final isFullSurahOnlyReciter = audioState.reciterId == 'aaqib_azeez_cc0' ||\r\n                audioState.reciterId == 'anas_adam_cc_by_sa';",
    "final isFullSurahOnlyReciter = audioState.reciterId == AnasAdamCatalog.reciterId;"
)

# 4. _showAudioLicensingNoticeDialog
old_notice = """            Text(
              isArabic
                  ? 'التزاماً بسياسة الأمانة الفكرية والنزاهة القانونية لتطبيق نُور، تتوفر حالياً تلاوات كامل المصحف الشريف (١١٤ سورة) بصوت القارئ عاقب عزيز موثقة برخص حرة (٨١ سورة برخصة CC0، و٣٣ سورة برخصة CC BY-SA 4.0). أما كبار القراء الكلاسيكيون (الحصري، المنشاوي، عبدالباسط، والعفاسي) فتسجيلاتهم معلقة بانتظار استكمال التراخيص وإجراءات الملكية الفكرية الرسمية.'
                  : 'In accordance with NOOR\\'s intellectual integrity and legal compliance policy, authentic recitations for all 114 Surahs are verified and available by Qari Aaqib Azeez (81 Surahs under CC0, and 33 Surahs under CC BY-SA 4.0). Classical reciters (Al-Husary, Al-Minshawi, AbdulBaset, Alafasy) remain withheld fail-closed pending formal redistribution licenses.',
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),"""

new_notice = """            Text(
              isArabic
                  ? 'التزاماً بسياسة الأمانة الفكرية والنزاهة القانونية لتطبيق نُور، تتوفر التلاوة الصوتية حالياً حصرياً بصوت القارئ أنس آدم (Anasskoko) برخصة المشاع الإبداعي (CC BY-SA 4.0 International) لـ 27 سورة موثقة بشكل مستقل (سورة الفاتحة، وسورة الحاقة، والسور من البلد إلى الناس). لا تتوفر تلاوة صوتية لباقي السور حالياً احتراماً لحقوق الملكية الفكرية، حيث عُلِّقت تسجيلات باقي القراء لحين اكتمال أذونات إعادة التوزيع المكتوبة.'
                  : 'In accordance with NOOR\\'s intellectual integrity and legal compliance policy, verified audio recordings are provided exclusively by Qari Anasskoko (Anas Adam) under CC BY-SA 4.0 International as an individually audited partial collection (27 Surahs: Al-Fatiha, Al-Haaqqah, and Al-Balad through An-Naas). Recitations for remaining surahs are not available at this time to protect copyright integrity, as unverified reciters remain fail-closed pending formal written redistribution permissions.',
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),"""

if old_notice in c:
    c = c.replace(old_notice, new_notice)
elif old_notice.replace('\n', '\r\n') in c:
    c = c.replace(old_notice.replace('\n', '\r\n'), new_notice.replace('\n', '\r\n'))

# 5. Top bar check
c = c.replace(
    'final isAvailable = DefaultAudioProvider.aaqibAzeezSurahUrls.containsKey(_currentSurahNumber);',
    'final isAvailable = AnasAdamCatalog.isSurahAvailable(_currentSurahNumber);'
)

with open('lib/features/quran/presentation/screens/quran_reader_screen.dart', 'w', encoding='utf-8') as f:
    f.write(c)

print('quran_reader_screen.dart updated successfully')
