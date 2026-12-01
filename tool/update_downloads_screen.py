with open('lib/features/quran/presentation/screens/reciters_downloads_screen.dart', 'r', encoding='utf-8') as f:
    c = f.read()

# Replace orElse fallback
c = c.replace(
    'orElse: () => DefaultAudioProvider.aaqibAzeezReciter,',
    'orElse: () => DefaultAudioProvider.anasAdamReciter,'
)

# Replace dialog explanation
old_dialog = """              ? 'سورة ${surah.nameArabic} غير متوفرة ضمن المجموعة الجزئية للقارئ المعتمد (${reciter.nameArabic.isNotEmpty ? reciter.nameArabic : reciter.name}). يقتصر هذا الأرشيف على ${reciter.availableSurahs?.length ?? 0} سورة فقط. يمكنك الانتقال إلى تلاوة القارئ عاقب عزيز للاستماع إلى كامل سور القرآن الكريم الـ 114.'
              : 'Surah ${surah.nameTransliteration} is not included in the partial collection of ${reciter.name} (${reciter.availableSurahs?.length ?? 0} Surahs available). You can switch to Qari Aaqib Azeez for the complete 114-Surah collection.',"""

new_dialog = """              ? 'سورة ${surah.nameArabic} غير متوفرة ضمن التسجيلات الموثقة للقارئ (${reciter.nameArabic.isNotEmpty ? reciter.nameArabic : reciter.name}). يقتصر هذا الأرشيف على ${reciter.availableSurahs?.length ?? 0} سورة موثقة برخصة CC BY-SA 4.0. لا تتوفر تلاوات لباقي السور حالياً التزاماً بسياسة حماية الحقوق الفكرية.'
              : 'Surah ${surah.nameTransliteration} is not included in the verified partial collection of ${reciter.name} (${reciter.availableSurahs?.length ?? 0} Surahs available under CC BY-SA 4.0). Remaining surahs are currently unavailable to uphold intellectual property integrity.',"""

if old_dialog in c:
    c = c.replace(old_dialog, new_dialog)
elif old_dialog.replace('\n', '\r\n') in c:
    c = c.replace(old_dialog.replace('\n', '\r\n'), new_dialog.replace('\n', '\r\n'))

with open('lib/features/quran/presentation/screens/reciters_downloads_screen.dart', 'w', encoding='utf-8') as f:
    f.write(c)

print('reciters_downloads_screen.dart updated successfully')
