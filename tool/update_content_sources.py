import json

sources_path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/content-sources.json'
with open(sources_path, 'r', encoding='utf-8') as f:
    data = json.load(f)

assets = data.get('assets', [])

# Check if QF CDN entry already exists
existing_qf = [a for a in assets if 'verses.quran.com' in a.get('filePath', '') or 'Quran Foundation' in a.get('filePath', '')]
if not existing_qf:
    new_asset = {
        "filePath": "services/audio/Quran Foundation CDN (verses.quran.com)",
        "contentType": "Quran Verse-by-Verse Audio Streaming",
        "upstreamSource": "Quran Foundation Content CDN (https://verses.quran.com/)",
        "upstreamLicense": "Quran Foundation Developer Terms (Streaming Display Grant - Max 7-Day Transient Cache)",
        "upstreamLicenseUrl": "https://api-docs.quran.com/legal/developer-terms/",
        "clearanceStatus": "NOT_LICENSE_VERIFIED — STREAMING PERMITTED UNDER QF TERMS WITHOUT RECORDING COPYRIGHT WARRANTY",
        "commercialRedistribution": False,
        "offlineBundling": False,
        "legalRisk": "QF Developer Terms grant technical streaming access to end users, but Section 8.1 disclaims all warranties of non-infringement ('AS IS'), and Section 9 requires developer indemnification. No affirmative written copyright assignment exists for underlying broadcaster recordings.",
        "mitigationAction": "Configured as isStreamingOnly: true with prominent in-app warning chip '⚠️ غير موثق الترخيص'. Permanent offline downloads are prohibited."
    }
    assets.append(new_asset)
    data['assets'] = assets
    with open(sources_path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print("Added Quran Foundation CDN entry to content-sources.json!")
else:
    print("Quran Foundation CDN entry already exists.")
