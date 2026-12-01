path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\docs\audit\NOOR_CONTENT_AND_LICENSE_REGISTER.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

# Replace Table row
old_pattern = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | **Current Portal Candidates:** Sheikh Maher Al-Muaiqly (Hafs), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali Al-Hudhaify (Hafs), Sheikh Ibrahim Al-Akhdar (Hafs), Sheikh Muhammad Ayyub (Hafs).<br>**Historical Archive Candidates:** Al-Hudhaify (Qaloon), Basfar (Hafs), Hafiz (Hafs), Al-Dawsari (Warsh), Al-Muhanna (Hafs). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; PARTIAL/UNVERIFIED CANDIDATE INVENTORY; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

new_pattern = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | **Captured Official Portal Listing (9 editions across 7 unique reciters):**<br>1. Ali Al-Hudhaify (Hafs)<br>2. Ali Al-Hudhaify (Shu'bah)<br>3. Ali Al-Hudhaify (Qalun)<br>4. Maher Al-Muaiqly (Hafs)<br>5. Muhammad Ayyub (Hafs)<br>6. Khalid Al-Muhanna (Hafs)<br>7. Ibrahim Al-Akhdar (Hafs)<br>8. Uthman Al-Siddiqi (Al-Susi)<br>9. Abdullah Al-Juhani (Ad-Duri).<br>**Separate Archival Recordings (Not on Portal):** Basfar (Hafs), Hafiz (Hafs), Al-Dawsari (Warsh). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. Inventory is marked UNRESOLVED pending live server query. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Unit tests validate catalog structure only and do not prove endpoints work. Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; INVENTORY UNRESOLVED; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

if old_pattern in text:
    text = text.replace(old_pattern, new_pattern)
    print("Updated table row in NOOR_CONTENT_AND_LICENSE_REGISTER.md")

# Replace Section 7.1 target reciters
text = text.replace(
    "- **Target Reciters / Masters (Current Official Portal Candidates):** Sheikh Maher Al-Muaiqly (Hafs 'an 'Asim), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Hafs 'an 'Asim), Sheikh Ibrahim Al-Akhdar (Hafs 'an 'Asim), Sheikh Muhammad Ayyub (Hafs 'an 'Asim). (Historical archive candidates kept strictly separate; 114-surah coverage and endpoints not inferred)",
    "- **Target Reciters / Masters (Captured Official Portal Listing — 9 editions across 7 unique reciters):** Ali Al-Hudhaify (Hafs, Shu'bah, Qalun), Maher Al-Muaiqly (Hafs), Muhammad Ayyub (Hafs), Khalid Al-Muhanna (Hafs), Ibrahim Al-Akhdar (Hafs), Uthman Al-Siddiqi (Al-Susi), Abdullah Al-Juhani (Ad-Duri). (Separate archival recordings: Basfar, Hafiz, Al-Dawsari; inventory marked UNRESOLVED pending live server verification; 114-surah coverage and endpoints not inferred)"
)

text = text.replace(
    "(تلاوات أصحاب الفضيلة المرشحة عبر البوابة: الشيخ ماهر المعيقلي [حفص]، والشيخ عثمان الصديقي [السوسي عن أبي عمرو]، والشيخ عبد الله الجهني [الدوري عن أبي عمرو]، والشيخ علي الحذيفي [حفص]، والشيخ إبراهيم الأخضر [حفص]، والشيخ محمد أيوب [حفص])",
    "(تلاوات أصحاب الفضيلة المرشحة عبر البوابة - 9 إصدارات لـ 7 قراء: الشيخ علي الحذيفي [حفص، شعبة، قالون]، والشيخ ماهر المعيقلي [حفص]، والشيخ محمد أيوب [حفص]، والشيخ خالد المهنا [حفص]، والشيخ إبراهيم الأخضر [حفص]، والشيخ عثمان الصديقي [السوسي]، والشيخ عبد الله الجهني [الدوري])"
)

with open(path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated NOOR_CONTENT_AND_LICENSE_REGISTER.md successfully with 9 editions")
