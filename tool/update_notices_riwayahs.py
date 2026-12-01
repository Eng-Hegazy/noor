path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\licenses\THIRD_PARTY_NOTICES.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

old_row = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | Sheikh Maher Al-Muaiqly, Sheikh Uthman Al-Siddiqi, Sheikh Abdullah bin Awad Al-Juhani, Sheikh Ali Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub (and historical recordings). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; PARTIAL/UNVERIFIED CANDIDATE INVENTORY; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

new_row = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | **Current Portal Candidates:** Sheikh Maher Al-Muaiqly (Hafs), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali Al-Hudhaify (Hafs), Sheikh Ibrahim Al-Akhdar (Hafs), Sheikh Muhammad Ayyub (Hafs).<br>**Historical Archive Candidates:** Al-Hudhaify (Qaloon), Basfar (Hafs), Hafiz (Hafs), Al-Dawsari (Warsh), Al-Muhanna (Hafs). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; PARTIAL/UNVERIFIED CANDIDATE INVENTORY; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

if old_row in text:
    text = text.replace(old_row, new_row)
    print("Updated table row in THIRD_PARTY_NOTICES.md")

text = text.replace(
    "- **Target Reciters / Masters (Reconciled Portal Candidate Listing):** Sheikh Maher Al-Muaiqly, Sheikh Uthman Al-Siddiqi, Sheikh Abdullah bin Awad Al-Juhani, Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub (Partial/Unverified Candidate Inventory; 114-surah coverage not inferred)",
    "- **Target Reciters / Masters (Current Official Portal Candidates):** Sheikh Maher Al-Muaiqly (Hafs 'an 'Asim), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Hafs 'an 'Asim), Sheikh Ibrahim Al-Akhdar (Hafs 'an 'Asim), Sheikh Muhammad Ayyub (Hafs 'an 'Asim). (Historical archive candidates kept strictly separate; 114-surah coverage and endpoints not inferred)"
)

text = text.replace(
    "- **Reciters (Partial/Unverified Candidate Inventory):** Sheikh Maher Al-Muaiqly, Sheikh Uthman Al-Siddiqi, Sheikh Abdullah bin Awad Al-Juhani, Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, Sheikh Muhammad Ayyub (endpoints unverified across network; gated fail-closed)",
    "- **Reciters (Current Official Portal Candidates):** Sheikh Maher Al-Muaiqly (Hafs 'an 'Asim), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Hafs 'an 'Asim), Sheikh Ibrahim Al-Akhdar (Hafs 'an 'Asim), Sheikh Muhammad Ayyub (Hafs 'an 'Asim).<br>- **Historical Archive Candidates (Archival / CD Publications):** Sheikh Ali Al-Hudhaify (Qaloon), Sheikh Abdullah Basfar (Hafs), Sheikh Imad Hafiz (Hafs), Sheikh Ibrahim Al-Dawsari (Warsh), Sheikh Khalid Al-Muhanna (Hafs). (All endpoints unverified across network; gated fail-closed)"
)

with open(path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated THIRD_PARTY_NOTICES.md successfully")
