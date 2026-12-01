with open('lib/features/quran/application/quran_audio_controller.dart', 'r', encoding='utf-8') as f:
    c = f.read()

# Replace defaults in QuranAudioState
c = c.replace("this.reciterId = 'aaqib_azeez_cc0',", "this.reciterId = 'anas_adam_cc_by_sa',")
c = c.replace("this.reciterName = 'Aaqib Azeez (Murattal - CC0 & CC BY-SA 4.0)',", "this.reciterName = 'Anasskoko (Anas Adam)',")
c = c.replace("this.reciterNameArabic = 'عاقب عزيز (مرتل - رخص مشاع إبداعي معتمدة)',", "this.reciterNameArabic = 'أنس آدم - Anasskoko (مرتل)',")

old_err = """      if (errStr.contains('full-surah continuous files') ||
          errStr.contains('does not support individual verse')) {
        arabicMsg = 'تسجيل هذا القارئ متوفر كسورة كاملة متصلة وليس مقاطع مجزأة لكل آية على حدة. يمكنك الاستماع إلى السورة كاملة أو اختيار قارئ يدعم تلاوة الآيات مجزأة (مثل الشيخ الحصري أو الشيخ العفاسي).';
      } else if (errStr.contains('anas adam') || errStr.contains('anas_adam')) {
        arabicMsg = 'هذه السورة غير متوفرة ضمن تلاوات القارئ أنس آدم (27 سورة متاحة). يمكنك الاستماع إليها عبر مجموعة عاقب عزيز الكاملة أو قراء الآيات مجزأة.';
      } else if (errStr.contains('aaqib azeez')) {
        arabicMsg = 'هذه السورة غير متوفرة ضمن تلاوات عاقب عزيز. يمكنك الاستماع إليها عبر قراء الآيات المجزأة كالحصري أو العفاسي.';
      } else {
        arabicMsg = 'خدمة التلاوة الصوتية معلقة حالياً بانتظار استكمال تراخيص إعادة التوزيع القانونية.';
      }"""

new_err = """      if (errStr.contains('full-surah continuous files') ||
          errStr.contains('does not support individual verse')) {
        arabicMsg = 'تسجيل هذا القارئ متوفر كسورة كاملة متصلة وليس مقاطع مجزأة لكل آية. يمكنك الاستماع إلى السورة كاملة.';
      } else if (errStr.contains('anas adam') || errStr.contains('anas_adam') || errStr.contains('anasskoko')) {
        arabicMsg = 'هذه السورة غير متوفرة ضمن تلاوات القارئ أنس آدم (متاح 27 سورة موثقة برخصة CC BY-SA 4.0).';
      } else {
        arabicMsg = 'خدمة التلاوة الصوتية لهذه السورة غير متاحة حالياً.';
      }"""

if old_err in c:
    c = c.replace(old_err, new_err)
elif old_err.replace('\n', '\r\n') in c:
    c = c.replace(old_err.replace('\n', '\r\n'), new_err.replace('\n', '\r\n'))
else:
    # search flexible
    import re
    c = re.sub(
        r"if \(errStr\.contains\('full-surah continuous files'\).*?arabicMsg = 'خدمة التلاوة الصوتية معلقة حالياً بانتظار استكمال تراخيص إعادة التوزيع القانونية\x2e';",
        new_err.strip(),
        c,
        flags=re.DOTALL
    )

with open('lib/features/quran/application/quran_audio_controller.dart', 'w', encoding='utf-8') as f:
    f.write(c)

print('quran_audio_controller.dart updated successfully')
