import json

with open('licenses/content-sources.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

data['geographicScope'] = (
    "The release validator covers documented assets shipped in the app. "
    "Quran recitations are restricted exclusively to the 27 independently verified Surahs by Qari Anasskoko (Anas Adam) "
    "under CC BY-SA 4.0 International as an audited partial collection; zero audio files are bundled in the APK "
    "(on-demand streaming and offline caching only). All other reciters remain disabled fail-closed. "
    "Do not rely on this manifest as a legal opinion or as a guarantee against store rejection."
)

for asset in data.get('assets', []):
    fp = asset.get('filePath', '')
    if 'Anas Adam' in fp or 'Anasskoko' in fp:
        asset['commercialRedistribution'] = True
        asset['clearanceStatus'] = 'CLEARED_WITH_DOCUMENTED_SCOPE'
        asset['requiredAttribution'] = (
            "Recited by Anasskoko (Anas Adam), published on Wikimedia Commons "
            "(User: Anasskoko - Wiki Loves Folklore 2021) under CC BY-SA 4.0 International as verified own work."
        )
        asset['notes'] = (
            "Uploaded by User:Anasskoko on Wikimedia Commons during Wiki Loves Folklore 2021 with source declared and "
            "verified file-by-file as 'own work' under CC BY-SA 4.0 International. Riwayah: Hafs 'an 'Asim. "
            "Zero audio files bundled in the APK binary (offlineBundling: false). Audio files streamed directly from "
            "Wikimedia Commons CDN or cached locally on-demand (streamingOrCachingAllowed: true) under the legal theory of "
            "an Aggregate (CC BY-SA 4.0 Section 2(a)(4)). 27 Surahs available (Surah 1, 69, and 90-114). Sole active reciter "
            "in NOOR. Handled as a verified partial collection with clear UI indicators for available vs withheld Surahs. "
            "Downloads preserve attribution sidecar metadata."
        )
        asset['action'] = "CLEARED — ENABLED AS SOLE ACTIVE RECITER (27 SURAHS VERIFIED UNDER CC BY-SA 4.0)"

with open('licenses/content-sources.json', 'w', encoding='utf-8') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print("content-sources.json updated successfully")
