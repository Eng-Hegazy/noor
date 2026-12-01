import json

path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\licenses\content-sources.json'
with open(path, 'r', encoding='utf-8') as f:
    data = json.load(f)

for asset in data.get('contentAssets', []):
    if 'King Fahd Glorious Quran Printing Complex' in asset.get('filePath', ''):
        asset['notes'] = (
            "Official public grant identified on qc-dev.qurancomplex.gov.sa/quran-audios/: 'التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة'. "
            "However, TCP connectivity test to 66.9.131.70:443 timed out in this test environment. "
            "Candidate inventory is classified as partial/unverified, with a strict distinction between: "
            "(1) Current Official Portal Candidates (6 reciters): Maher Al-Muaiqly (Hafs), Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr), Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr), Ali Al-Hudhaify (Hafs), Ibrahim Al-Akhdar (Hafs), Muhammad Ayyub (Hafs); "
            "and (2) Historical/Archive Complex Candidates (5 reciters from older studio/physical releases): Al-Hudhaify (Qaloon), Basfar (Hafs), Hafiz (Hafs), Al-Dawsari (Warsh), Al-Muhanna (Hafs). "
            "114-surah coverage and working endpoints are NOT inferred. "
            "Kept strictly disabled from selection and playback fail-closed to avoid exposing broken options. "
            "Transient buffering is a technical inference; attribution is provided as good practice; permanent offline downloads are strictly disabled."
        )

for cand in data.get('evaluatedLicensingCandidates', []):
    if 'King Fahd Glorious Quran Printing Complex' in cand.get('candidate', ''):
        cand['restrictionsOrUncertainties'] = (
            "Permission identified from official portal. However, TCP connectivity test to 66.9.131.70:443 timed out in this test environment, and exact individual audio file URLs have not been verified across the wire. "
            "Inventory is strictly separated: current portal candidates (Al-Muaiqly [Hafs], Al-Siddiqi [Al-Susi], Al-Juhani [Ad-Duri], Al-Hudhaify [Hafs], Al-Akhdar [Hafs], Muhammad Ayyub [Hafs]) vs historical archive candidates (Al-Hudhaify [Qaloon], Basfar [Hafs], Hafiz [Hafs], Al-Dawsari [Warsh], Al-Muhanna [Hafs]). "
            "114-surah coverage and working endpoints are NOT inferred. "
            "Catalog remains feature-gated fail-closed with 0 selectable/playable reciters. "
            "Transient buffering is a technical inference; permanent offline downloads remain disabled pending explicit confirmation."
        )
        cand['classification'] = "PERMISSION_IDENTIFIED_PARTIAL_UNVERIFIED_INVENTORY_ENDPOINTS_UNVERIFIED — FEATURE_GATED_FAIL_CLOSED"

with open(path, 'w', encoding='utf-8', newline='\r\n') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write('\r\n')

print('Updated content-sources.json successfully')
