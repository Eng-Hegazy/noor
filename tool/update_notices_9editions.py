path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\licenses\THIRD_PARTY_NOTICES.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

old_row = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | **Current Portal Candidates:** Sheikh Maher Al-Muaiqly (Hafs), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali Al-Hudhaify (Hafs), Sheikh Ibrahim Al-Akhdar (Hafs), Sheikh Muhammad Ayyub (Hafs).<br>**Historical Archive Candidates:** Al-Hudhaify (Qaloon), Basfar (Hafs), Hafiz (Hafs), Al-Dawsari (Warsh), Al-Muhanna (Hafs). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; PARTIAL/UNVERIFIED CANDIDATE INVENTORY; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

new_row = """| **King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد)** | **Captured Official Portal Listing (9 editions across 7 unique reciters):**<br>1. Ali Al-Hudhaify (Hafs)<br>2. Ali Al-Hudhaify (Shu'bah)<br>3. Ali Al-Hudhaify (Qalun)<br>4. Maher Al-Muaiqly (Hafs)<br>5. Muhammad Ayyub (Hafs)<br>6. Khalid Al-Muhanna (Hafs)<br>7. Ibrahim Al-Akhdar (Hafs)<br>8. Uthman Al-Siddiqi (Al-Susi)<br>9. Abdullah Al-Juhani (Ad-Duri).<br>**Separate Archival Recordings (Not on Portal):** Basfar (Hafs), Hafiz (Hafs), Al-Dawsari (Warsh). | Official public grant identified on portal: «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة». TCP connection to `66.9.131.70:443` timed out from test environment. Inventory marked UNRESOLVED pending live server query. | Public application streaming grant identified; exact individual audio URLs unverified across wire. Coverage not inferred (no claim of 114 surahs). Unit tests validate catalog structure only and do not prove endpoints work. Offline downloads disabled fail-closed. | **PERMISSION IDENTIFIED; INVENTORY UNRESOLVED; TECHNICAL ENDPOINTS UNVERIFIED — FEATURE-GATED FAIL-CLOSED** |"""

if old_row in text:
    text = text.replace(old_row, new_row)
    print("Updated table row in THIRD_PARTY_NOTICES.md")

text = text.replace(
    "- **Target Reciters / Masters (Current Official Portal Candidates):** Sheikh Maher Al-Muaiqly (Hafs 'an 'Asim), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Hafs 'an 'Asim), Sheikh Ibrahim Al-Akhdar (Hafs 'an 'Asim), Sheikh Muhammad Ayyub (Hafs 'an 'Asim). (Historical archive candidates kept strictly separate; 114-surah coverage and endpoints not inferred)",
    "- **Target Reciters / Masters (Captured Official Portal Listing — 9 editions across 7 unique reciters):** Ali Al-Hudhaify (Hafs, Shu'bah, Qalun), Maher Al-Muaiqly (Hafs), Muhammad Ayyub (Hafs), Khalid Al-Muhanna (Hafs), Ibrahim Al-Akhdar (Hafs), Uthman Al-Siddiqi (Al-Susi), Abdullah Al-Juhani (Ad-Duri). (Separate archival recordings: Basfar, Hafiz, Al-Dawsari; inventory marked UNRESOLVED pending live server verification; 114-surah coverage and endpoints not inferred)"
)

text = text.replace(
    "- **Reciters (Current Official Portal Candidates):** Sheikh Maher Al-Muaiqly (Hafs 'an 'Asim), Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Hafs 'an 'Asim), Sheikh Ibrahim Al-Akhdar (Hafs 'an 'Asim), Sheikh Muhammad Ayyub (Hafs 'an 'Asim).<br>- **Historical Archive Candidates (Archival / CD Publications):** Sheikh Ali Al-Hudhaify (Qaloon), Sheikh Abdullah Basfar (Hafs), Sheikh Imad Hafiz (Hafs), Sheikh Ibrahim Al-Dawsari (Warsh), Sheikh Khalid Al-Muhanna (Hafs). (All endpoints unverified across network; gated fail-closed)",
    "- **Reciters (Captured Official Portal Listing — 9 Editions / 7 Reciters):** Ali Al-Hudhaify (Hafs, Shu'bah, Qalun), Maher Al-Muaiqly (Hafs), Muhammad Ayyub (Hafs), Khalid Al-Muhanna (Hafs), Ibrahim Al-Akhdar (Hafs), Uthman Al-Siddiqi (Al-Susi), Abdullah Al-Juhani (Ad-Duri).<br>- **Separate Archival Recordings (Not on Portal):** Abdullah Basfar (Hafs), Imad Hafiz (Hafs), Ibrahim Al-Dawsari (Warsh). (All endpoints unverified across network; gated fail-closed)"
)

with open(path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Updated THIRD_PARTY_NOTICES.md successfully with 9 editions")
