import json

path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\licenses\content-sources.json'
with open(path, 'r', encoding='utf-8') as f:
    data = json.load(f)

for asset in data.get('contentAssets', []):
    if 'King Fahd Glorious Quran Printing Complex' in asset.get('filePath', ''):
        asset['notes'] = (
            "Official public grant identified on qc-dev.qurancomplex.gov.sa/quran-audios/: 'التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة'. "
            "However, direct TCP connection to 66.9.131.70:443 timed out in this test environment. "
            "Inventory is classified as UNRESOLVED pending live server query and official verification, rather than complete. "
            "Captured official portal listing documents 9 editions across 7 unique reciters: "
            "5 Hafs editions (Ali Al-Hudhaify, Maher Al-Muaiqly, Muhammad Ayyub, Khalid Al-Muhanna, Ibrahim Al-Akhdar), "
            "Ali Al-Hudhaify in Shu'bah, Ali Al-Hudhaify in Qalun, Uthman Al-Siddiqi in Al-Susi, and Abdullah bin Awad Al-Juhani in Ad-Duri. "
            "Archival physical recordings not on portal (Basfar [Hafs], Hafiz [Hafs], Al-Dawsari [Warsh]) are kept strictly separate. "
            "114-surah coverage and working endpoints are NOT inferred. "
            "Kept strictly disabled from selection and playback fail-closed (clearedReciters is empty). "
            "Unit tests validate catalog structure only and do not prove audio endpoints work."
        )

for cand in data.get('evaluatedLicensingCandidates', []):
    if 'King Fahd Glorious Quran Printing Complex' in cand.get('candidate', ''):
        cand['restrictionsOrUncertainties'] = (
            "Permission identified from official portal. TCP connectivity to 66.9.131.70:443 timed out from test environment. "
            "Inventory is classified as UNRESOLVED pending live server query: captured listing documents 9 editions across 7 unique reciters "
            "(5 Hafs editions [Hudhaify, Muaiqly, Muhammad Ayyub, Khalid Al-Muhanna, Ibrahim Al-Akhdar], Hudhaify/Shu'bah, Hudhaify/Qalun, Al-Siddiqi/Susi, Al-Juhani/Duri), "
            "with separate archival recordings not on portal (Basfar, Hafiz, Al-Dawsari). "
            "114-surah coverage and working endpoints are NOT inferred. Catalog remains feature-gated fail-closed with 0 selectable/playable reciters. "
            "Unit tests validate catalog structure only and do not prove endpoints work. "
            "Transient buffering is a technical inference; permanent offline downloads remain disabled pending explicit confirmation."
        )
        cand['classification'] = "PERMISSION_IDENTIFIED_INVENTORY_UNRESOLVED_ENDPOINTS_UNVERIFIED — FEATURE_GATED_FAIL_CLOSED"

with open(path, 'w', encoding='utf-8', newline='\r\n') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write('\r\n')

print('Updated content-sources.json successfully with 9 portal editions / 7 reciters')
