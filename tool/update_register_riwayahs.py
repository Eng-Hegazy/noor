path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\docs\audit\NOOR_CONTENT_AND_LICENSE_REGISTER.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

# Replace Table row
old_pattern = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | Sheikh Maher Al-Muaiqly, Sheikh Uthman Al-Siddiqi, Sheikh Abdullah bin Awad Al-Juhani, Sheikh Ali Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub (and historical recordings). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; PARTIAL/UNVERIFIED CANDIDATE INVENTORY; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

new_pattern = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | **Current Portal Candidates:** Sheikh Maher Al-Muaiqly (Hafs), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali Al-Hudhaify (Hafs), Sheikh Ibrahim Al-Akhdar (Hafs), Sheikh Muhammad Ayyub (Hafs).<br>**Historical Archive Candidates:** Al-Hudhaify (Qaloon), Basfar (Hafs), Hafiz (Hafs), Al-Dawsari (Warsh), Al-Muhanna (Hafs). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; PARTIAL/UNVERIFIED CANDIDATE INVENTORY; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

if old_pattern in text:
    text = text.replace(old_pattern, new_pattern)
    print("Updated table row in NOOR_CONTENT_AND_LICENSE_REGISTER.md")

# Replace Section 7.1 target reciters
text = text.replace(
    "- **Target Reciters / Masters (Reconciled Portal Candidate Listing):** Sheikh Maher Al-Muaiqly, Sheikh Uthman Al-Siddiqi, Sheikh Abdullah bin Awad Al-Juhani, Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub (Partial/Unverified Candidate Inventory; 114-surah coverage not inferred)",
    "- **Target Reciters / Masters (Current Official Portal Candidates):** Sheikh Maher Al-Muaiqly (Hafs 'an 'Asim), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Hafs 'an 'Asim), Sheikh Ibrahim Al-Akhdar (Hafs 'an 'Asim), Sheikh Muhammad Ayyub (Hafs 'an 'Asim). (Historical archive candidates kept strictly separate; 114-surah coverage and endpoints not inferred)"
)

text = text.replace(
    "(تلاوات أصحاب الفضيلة المرشحة: الشيخ ماهر المعيقلي، والشيخ عثمان الصديقي، والشيخ عبد الله الجهني، والشيخ علي الحذيفي، والشيخ إبراهيم الأخضر، والشيخ محمد أيوب)",
    "(تلاوات أصحاب الفضيلة المرشحة عبر البوابة: الشيخ ماهر المعيقلي [حفص]، والشيخ عثمان الصديقي [السوسي عن أبي عمرو]، والشيخ عبد الله الجهني [الدوري عن أبي عمرو]، والشيخ علي الحذيفي [حفص]، والشيخ إبراهيم الأخضر [حفص]، والشيخ محمد أيوب [حفص])"
)

with open(path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated NOOR_CONTENT_AND_LICENSE_REGISTER.md successfully")
