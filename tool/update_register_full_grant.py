path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\docs\audit\NOOR_CONTENT_AND_LICENSE_REGISTER.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

full_grant_ar = (
    "«بناء على موافقة معالي وزير الشؤون الإسلامية والدعوة والإرشاد، المشرف العام على مجمع الملك فهد لطباعة المصحف الشريف، "
    "يتشـرَّف المجمع بإتاحة النسخ الرقمية من التلاوات الصوتية المدرجة في هذه الصفحة للاستخدام العام مجاناً في التطبيقات "
    "الحاسوبية ومواقع وقنوات البث الإذاعي، ومواقع الإنترنت، وأعمال الجهات الحكومية والجهات والمؤسسات الخاصة وغيرها، "
    "وذلك داخل المملكة العربية السعودية وخارجها. والمجمع ليس مسؤولاً عن الأخطاء الفنية، أو البرمجية التي تحدُثُ من استخدام النسخة المذكورة. "
    "نسأل الله أن ينفع المسلمين بهذا العمل المبارك.»"
)

full_grant_en = (
    "*\"Based on the approval of His Excellency the Minister of Islamic Affairs, Dawah and Guidance, General Supervisor of the King Fahd Glorious Quran Printing Complex, "
    "the Complex is honoured to make the digital copies of the audio recitations listed on this page available free of charge for public use in computer applications, "
    "websites, radio broadcast stations and channels, internet websites, and works of government bodies, private institutions, and others, inside and outside the Kingdom of Saudi Arabia. "
    "The Complex is not responsible for technical or software errors that occur from using the aforementioned copy. We ask Allah to benefit Muslims through this blessed work.\"*"
)

old_quote = """- **Official Public Use Grant Located:**
  > «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة»
  > *"Digital recitations are available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom."*
  (Official KFGQPC Audio Developer Portal: `https://qc-dev.qurancomplex.gov.sa/quran-audios/`)"""

new_quote = f"""- **Official Public Use Grant Located (Verbatim Text):**
  > {full_grant_ar}
  >
  > {full_grant_en}
  (Official KFGQPC Audio Developer Portal: `https://qc-dev.qurancomplex.gov.sa/quran-audios/` / Usage Rights Section)"""

if old_quote in text:
    text = text.replace(old_quote, new_quote)
    print("Replaced grant text in NOOR_CONTENT_AND_LICENSE_REGISTER.md")

with open(path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated NOOR_CONTENT_AND_LICENSE_REGISTER.md successfully")
