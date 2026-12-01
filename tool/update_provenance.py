with open('lib/features/settings/presentation/screens/content_provenance_screen.dart', 'r', encoding='utf-8') as f:
    c = f.read()

old_block = """    ProvenanceItem(
      titleAr: 'التلاوة الصوتية المعتمدة (القارئ عاقب عزيز)',
      titleEn: 'Verified Quran Audio Recitation (Qari Aaqib Azeez)',
      categoryAr: 'الصوتيات والتلاوة',
      categoryEn: 'Audio Recitations',
      sourceAr: 'ويكيميديا كومنز (User: Atcovi) - تسجيل كامل للمصحف الشريف (١١٤ سورة)',
      sourceEn: 'Wikimedia Commons (User: Atcovi) - Complete 114-Surah Recitation',
      licenseAr: 'المشاع الإبداعي: ٨١ سورة (CC0 1.0) و ٣٣ سورة (CC BY-SA 4.0)',
      licenseEn: 'Creative Commons: 81 Surahs (CC0 1.0) & 33 Surahs (CC BY-SA 4.0)',
      detailsAr: 'تسجيل صوتي كامل لجميع سور القرآن الكريم الـ ١١٤ بصوت القارئ عاقب عزيز، منشور برخص المشاع الإبداعي المفتوحة؛ ٨١ سورة وقف عام CC0، و٣٣ سورة برخصة المشاركة بالمثل CC BY-SA 4.0، يتم تشغيلها وتخزينها محلياً دون أي تعديل كمجموعة مستقلة وفق البند 2(a)(4).',
      detailsEn: 'Complete 114-Surah recitation by Qari Aaqib Azeez published on Wikimedia Commons under open Creative Commons licenses: 81 Surahs dedicated under CC0 1.0, and 33 Surahs under CC BY-SA 4.0. Streamed on-demand and cached unmodified as an Aggregate under Section 2(a)(4).',
      icon: Icons.record_voice_over_outlined,
    ),
"""

if old_block in c:
    c = c.replace(old_block, '')
elif old_block.replace('\n', '\r\n') in c:
    c = c.replace(old_block.replace('\n', '\r\n'), '')

with open('lib/features/settings/presentation/screens/content_provenance_screen.dart', 'w', encoding='utf-8') as f:
    f.write(c)

print('content_provenance_screen.dart updated')

# Now update test/features/settings/content_provenance_screen_test.dart
with open('test/features/settings/content_provenance_screen_test.dart', 'r', encoding='utf-8') as f:
    tc = f.read()

tc = tc.replace("expect(find.text('Verified Quran Audio Recitation (Qari Aaqib Azeez)'), findsOneWidget);", "expect(find.text('Verified Quran Audio Recitation (Qari Anas Adam)'), findsOneWidget);")
tc = tc.replace("expect(find.textContaining('Atcovi', findRichText: true), findsWidgets);", "expect(find.textContaining('Anasskoko', findRichText: true), findsWidgets);")
tc = tc.replace("expect(find.text('التلاوة الصوتية المعتمدة (القارئ عاقب عزيز)'), findsOneWidget);", "expect(find.text('التلاوة الصوتية المعتمدة (القارئ أنس آدم)'), findsOneWidget);")

with open('test/features/settings/content_provenance_screen_test.dart', 'w', encoding='utf-8') as f:
    f.write(tc)

print('content_provenance_screen_test.dart updated')
