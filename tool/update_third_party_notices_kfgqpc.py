path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/THIRD_PARTY_NOTICES.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

notice_kfgqpc = """
### 6. King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد لطباعة المصحف الشريف)
- **Asset:** Quran Audio Recitations (Official Medina Murattal Recordings)
- **Reciters:** Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub
- **Licensor:** King Fahd Glorious Quran Printing Complex, Medina, Kingdom of Saudi Arabia
- **Source Portal:** https://qc-dev.qurancomplex.gov.sa/quran-audios/
- **License / Grant:** Official Public Use Grant for Computer Applications, Websites & Broadcast Channels
- **Official Grant Text:**
  > «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة»
  > *"Digital recitations are available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom."*
- **Scope in NOOR:** In-app streaming playback permitted; acoustic integrity strictly preserved; offline bulk downloads disabled fail-closed; zero advertising, zero subscription fees.
"""

if 'Official Public Use Grant for Computer Applications' not in text:
    text += '\n---\n' + notice_kfgqpc
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)
    print('Added KFGQPC notice to THIRD_PARTY_NOTICES.md')
else:
    print('KFGQPC notice already present in THIRD_PARTY_NOTICES.md')
