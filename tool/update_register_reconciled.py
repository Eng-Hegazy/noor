import re

path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\docs\audit\NOOR_CONTENT_AND_LICENSE_REGISTER.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

# Update Table 3.5 Row for KFGQPC
old_row = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | Sheikh Ali Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub. Official Medina Mus'haf Murattal recordings. | Master phonograms owned and funded by the Ministry of Islamic Affairs, Dawah and Guidance (KSA). Authorized for personal listening via official portal. | Third-party app redistribution or bundling requires formal inter-institutional memorandum or written license from KFGQPC management. No open API or permissive license deed is attached. | **PROHIBITED WITHOUT WRITTEN INSTITUTIONAL LICENSE** |"""

new_row = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | Sheikh Maher Al-Muaiqly, Sheikh Uthman Al-Siddiqi, Sheikh Abdullah bin Awad Al-Juhani, Sheikh Ali Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub (and historical recordings). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; PARTIAL/UNVERIFIED CANDIDATE INVENTORY; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

if old_row in text:
    text = text.replace(old_row, new_row)
    print("Replaced old table row for KFGQPC")
else:
    print("Old table row not found, checking regex replacement")

# Update Section 7.1 target reciters and draft
text = text.replace(
    "- **Target Reciters / Masters:** Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub (Medina Mushaf Murattal Recordings)",
    "- **Target Reciters / Masters (Reconciled Portal Candidate Listing):** Sheikh Maher Al-Muaiqly, Sheikh Uthman Al-Siddiqi, Sheikh Abdullah bin Awad Al-Juhani, Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub (Partial/Unverified Candidate Inventory; 114-surah coverage not inferred)"
)

text = text.replace(
    "(تلاوات أصحاب الفضيلة: الشيخ علي بن عبد الرحمن الحذيفي، والشيخ إبراهيم الأخضر، والشيخ محمد أيوب)",
    "(تلاوات أصحاب الفضيلة المرشحة: الشيخ ماهر المعيقلي، والشيخ عثمان الصديقي، والشيخ عبد الله الجهني، والشيخ علي الحذيفي، والشيخ إبراهيم الأخضر، والشيخ محمد أيوب)"
)

text = text.replace(
    "recitations of Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, and Sheikh Muhammad Ayyub",
    "recitations of Sheikh Maher Al-Muaiqly, Sheikh Uthman Al-Siddiqi, Sheikh Abdullah bin Awad Al-Juhani, Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, and Sheikh Muhammad Ayyub"
)

with open(path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated NOOR_CONTENT_AND_LICENSE_REGISTER.md successfully")
