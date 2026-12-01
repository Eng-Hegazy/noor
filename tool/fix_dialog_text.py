with open('lib/features/quran/presentation/screens/reciters_downloads_screen.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

new_lines = []
skip = False
for i, l in enumerate(lines):
    if 'content: Text(' in l and i > 180 and i < 186:
        new_lines.append(l)
        new_lines.append("          isArabic\n")
        new_lines.append("              ? 'سورة ${surah.nameArabic} غير متوفرة ضمن التسجيلات الموثقة للقارئ (${reciter.nameArabic.isNotEmpty ? reciter.nameArabic : reciter.name}). يقتصر هذا الأرشيف على ${reciter.availableSurahs?.length ?? 0} سورة موثقة برخصة CC BY-SA 4.0. لا تتوفر تلاوات لباقي السور حالياً التزاماً بسياسة حماية الحقوق الفكرية.'\n")
        new_lines.append("              : 'Surah ${surah.nameTransliteration} is not included in the verified partial collection of ${reciter.name} (${reciter.availableSurahs?.length ?? 0} Surahs available under CC BY-SA 4.0). Remaining surahs are currently unavailable to uphold intellectual property integrity.',\n")
        new_lines.append("          style: const TextStyle(fontSize: 14, height: 1.4),\n")
        skip = True
        continue
    if skip:
        if 'actions: [' in l:
            skip = False
            new_lines.append(l)
        continue
    new_lines.append(l)

with open('lib/features/quran/presentation/screens/reciters_downloads_screen.dart', 'w', encoding='utf-8') as f:
    f.writelines(new_lines)

print('Updated dialog text cleanly')
