import re

path = r'C:\noor3\noor-flutter-scaffold-fixed\noor\lib\features\settings\presentation\screens\content_provenance_screen.dart'

with open(path, 'r', encoding='utf-8') as f:
    content = f.read()

new_item = '''    ProvenanceItem(
      titleAr: 'الأذان الصوتي المحلي (ملفات المستخدم الخاصة)',
      titleEn: 'Local-First User Adhan Audio',
      categoryAr: 'الصوتيات والمنبه',
      categoryEn: 'Audio & Alarms',
      sourceAr: 'التخزين المحلي للهاتف (Private App Storage / SAF)',
      sourceEn: 'Local Device Storage (Private Sandbox / SAF)',
      licenseAr: 'استخدام شخصي محلي (Private Non-Commercial Playback)',
      licenseEn: 'Private On-Device Use (Zero Bundled Audio)',
      detailsAr: 'يلتزم تطبيق "نور" بالسيادة الرقمية والأمانة الفكرية؛ لا يتضمن التطبيق أي تسجيلات أذان تجارية مدمجة منعاً للنزاعات الحقوقية. يتيح التطبيق للمستخدم اختيار ملف الأذان بصوته أو تفضيله الخاص عبر منتقي الملفات الرسمي للهاتف، ويبقى الملف مخزناً محلياً على الجهاز فقط دون أي رفع أو مزامنة سحابية.',
      detailsEn: 'NOOR bundles zero proprietary Adhan recordings into the binary to protect religious integrity and rights compliance. Users may configure custom local audio files via the native system picker, stored exclusively on-device in private sandboxed storage with zero telemetry or network transfer.',
      icon: Icons.notifications_active_outlined,
    ),
  ];'''

if 'Local-First User Adhan Audio' not in content:
    content = content.replace('  ];\n\n  @override', new_item + '\n\n  @override')
    content = content.replace('  ];\r\n\r\n  @override', new_item + '\r\n\r\n  @override')
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    print("UPDATED PROVENANCE")
else:
    print("ALREADY PRESENT")
