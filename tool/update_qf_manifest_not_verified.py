import json

manifest_path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/quran-recitations-verified-manifest.json'
with open(manifest_path, 'r', encoding='utf-8') as f:
    data = json.load(f)

qf = data.get('quranFoundationApiIntegration', {})

rights_holders = {
    'qf_sudais': "Presidency for Religious Affairs of the Two Holy Mosques (Makkah Taraweeh recordings) - No written open redistribution license on file.",
    'qf_shatri': "Private studio recordings (Abu Bakr al-Shatri) - No written open redistribution license on file.",
    'qf_rifai': "Private studio recordings (Hani ar-Rifai) - No written open redistribution license on file.",
    'qf_shuraym': "Presidency for Religious Affairs of the Two Holy Mosques (Makkah Taraweeh recordings) - No written open redistribution license on file.",
    'qf_alafasy': "Alafasy TV / Mashari Alafasy media company - No written open redistribution license on file.",
    'qf_abdulbaset_murattal': "Egyptian Radio and Television Union (ERTU Maspero) / Sono Cairo - No written open redistribution license on file.",
    'qf_abdulbaset_mujawwad': "Egyptian Radio and Television Union (ERTU Maspero) / Sono Cairo - No written open redistribution license on file.",
    'qf_minshawi_murattal': "Egyptian Radio and Television Union (ERTU Maspero) - No written open redistribution license on file.",
    'qf_minshawi_mujawwad': "Egyptian Radio and Television Union (ERTU Maspero) - No written open redistribution license on file.",
}

updated_reciters = []
for r in qf.get('reciters', []):
    rid = r.get('reciterId')
    updated_reciters.append({
        **r,
        "clearanceStatus": "NOT_LICENSE_VERIFIED",
        "upstreamRightsHolder": rights_holders.get(rid, "Unknown/Unverified third-party broadcaster"),
        "permittedUse": "App-side direct streaming for end users under QF Developer Terms Section 2.1 & 2.2. Caching capped at 7 days under Section 3.1. Permanent downloads prohibited.",
        "unresolvedLimits": "No written copyright deed from original broadcasters/estates. Subject to QF Section 8.1 non-infringement disclaimer and Section 9 developer indemnity.",
        "finalAppStatus": "Enabled as NOT_LICENSE_VERIFIED with prominent in-app warning badge."
    })

qf['reciters'] = updated_reciters
qf['clearanceVerdict'] = "NOT_LICENSE_VERIFIED"
qf['legalAssessment'] = (
    "Quran Foundation Developer Terms grant technical API/CDN display permission, but Section 8.1 "
    "explicitly disclaims all warranties of non-infringement, and Section 9 requires developer indemnification. "
    "No affirmative written copyright assignment or chain-of-title exists for the underlying sound recordings. "
    "Recordings are marked as NOT_LICENSE_VERIFIED with warning UI in-app."
)
qf['rightsClarificationInquiry'] = (
    "Official developer inquiry contact under Developer Terms Section 3.2 and Section 12 is developers@quran.com. "
    "Clarification request logged: QF Developer Terms do not warrant or sublicense underlying third-party master recording rights."
)

data['quranFoundationApiIntegration'] = qf

with open(manifest_path, 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("Updated quran-recitations-verified-manifest.json successfully!")
