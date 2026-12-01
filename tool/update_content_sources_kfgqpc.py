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
        c['streamingOrCachingAllowed'] = True
        c['modificationAllowed'] = False
        c['attributionRequirement'] = 'Mandatory attribution to King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف بالمدينة النبوية).'
        c['restrictionsOrUncertainties'] = 'Official public use grant authorizes in-app streaming in computer applications and websites inside and outside Saudi Arabia. Offline bulk downloading is unstated/ambiguous and is kept strictly disabled fail-closed. Datacenter perimeter firewall currently times out inbound TCP connections on port 443 from non-KSA IP addresses; clarification requested from the Complex regarding global CDN media routing.'
        c['classification'] = 'CLEARED_WITH_DOCUMENTED_SCOPE (IN_APP_STREAMING_ONLY; OFFLINE_DOWNLOADS_DISABLED)'
        break

# Add KFGQPC to assets if not present
kfgqpc_asset_found = False
for a in data.get('assets', []):
    if 'King Fahd' in a.get('filePath', ''):
        kfgqpc_asset_found = True
        break

if not kfgqpc_asset_found:
    data['assets'].append({
        'filePath': 'services/audio/King Fahd Glorious Quran Printing Complex (Official Recitations)',
        'contentType': 'Quran Audio Recitations (Sheikh Al-Hudhaify, Sheikh Al-Akhdar, Sheikh Muhammad Ayyub)',
        'upstreamSource': 'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
        'sourcePortalUrl': 'https://qc-dev.qurancomplex.gov.sa/quran-audios/',
        'license': 'Official Public Use Grant for Computer Applications & Websites',
        'officialPermissionTextArabic': 'التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة',
        'officialPermissionTextEnglish': 'Digital recitations are available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom.',
        'commercialRedistribution': False,
        'offlineBundling': False,
        'streamingAllowed': True,
        'offlineDownloadingAllowed': False,
        'action': 'ACTIVE (IN-APP STREAMING ONLY) - OFFLINE DOWNLOADS DISABLED FAIL-CLOSED',
        'clearanceStatus': 'CLEARED_WITH_DOCUMENTED_SCOPE (IN_APP_STREAMING_ONLY)',
        'notes': 'Authorized under the official public use grant issued by the King Fahd Complex on qc-dev.qurancomplex.gov.sa/quran-audios/ for computer applications and websites inside and outside Saudi Arabia. Only direct official Complex endpoints are utilized (no third-party mirrors). Downloads and bulk offline storage are kept strictly disabled fail-closed. Network connectivity to qc-dev.qurancomplex.gov.sa:443 from non-KSA IP addresses currently experiences datacenter firewall timeouts; official clarification requested regarding public global CDN routing.'
    })

with open(path, 'w', encoding='utf-8') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print('Updated content-sources.json successfully!')
