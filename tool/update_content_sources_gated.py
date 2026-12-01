import json

path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/content-sources.json'
with open(path, 'r', encoding='utf-8') as f:
    data = json.load(f)

# Update evaluatedLicensingCandidates for KFGQPC
for c in data.get('evaluatedLicensingCandidates', []):
    if 'King Fahd' in c.get('candidate', ''):
        c['candidate'] = 'King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد لطباعة المصحف الشريف)'
        c['authorOrRightsHolder'] = 'King Fahd Glorious Quran Printing Complex / Ministry of Islamic Affairs, Dawah and Guidance (KSA)'
        c['sourceUrl'] = 'https://qc-dev.qurancomplex.gov.sa/quran-audios/'
        c['licenseType'] = 'Official Public Use Grant for Computer Applications, Websites & Broadcast Channels'
        c['quotedLicenseClause'] = 'التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة (Digital recitations are available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom).'
        c['commercialMobileAppAllowed'] = True
        c['offlineBundlingAllowed'] = False
        c['streamingOrCachingAllowed'] = False
        c['modificationAllowed'] = False
        c['attributionRequirement'] = 'Attribution provided as good practice (not stated as contractual mandate in permission text).'
        c['restrictionsOrUncertainties'] = 'Permission identified from official portal. However, TCP connectivity test to 66.9.131.70:443 timed out in this test environment, and exact individual audio file URLs have not been verified across the wire. Catalog remains feature-gated fail-closed. Transient buffering is a technical inference; permanent offline downloads remain disabled pending explicit confirmation.'
        c['classification'] = 'PERMISSION_IDENTIFIED_ENDPOINTS_UNVERIFIED — FEATURE_GATED_FAIL_CLOSED'
        break

# Update assets in content-sources.json
for a in data.get('assets', []):
    if 'King Fahd' in a.get('filePath', ''):
        a['clearanceStatus'] = 'GATED_UNVERIFIED — TECHNICAL ENDPOINTS UNVERIFIED (PERMISSION IDENTIFIED)'
        a['action'] = 'DISABLED AND GATED — TECHNICAL ENDPOINTS UNVERIFIED'
        a['commercialRedistribution'] = False
        a['offlineBundling'] = False
        a['streamingAllowed'] = False
        a['offlineDownloadingAllowed'] = False
        a['notes'] = "Official public grant identified on qc-dev.qurancomplex.gov.sa/quran-audios/: 'التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة'. However, TCP connectivity test to 66.9.131.70:443 timed out in this test environment. Exact file URLs and representative files remain unverified. Kept strictly disabled from selection and playback fail-closed to avoid exposing broken options. Transient buffering is a technical inference; attribution is provided as good practice; permanent offline downloads are strictly disabled."
        break

with open(path, 'w', encoding='utf-8') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print('Updated content-sources.json with gated status!')
