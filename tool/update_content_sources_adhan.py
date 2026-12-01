import json

path = r'C:\noor3\noor-flutter-scaffold-fixed\noor\licenses\content-sources.json'

with open(path, 'r', encoding='utf-8') as f:
    data = json.load(f)

# Filter out any malformed or previous adhan architecture entry
filtered_assets = []
for asset in data.get('assets', []):
    if asset.get('domain') == 'Adhan Audio Architecture (User-Provided On-Device Audio)':
        continue
    if asset.get('filePath') == 'lib/features/prayer/presentation/widgets/adhan_audio_card.dart':
        continue
    filtered_assets.append(asset)

new_entry = {
    "filePath": "lib/features/prayer/presentation/widgets/adhan_audio_card.dart",
    "contentType": "Local-First User Adhan Audio Playback Architecture",
    "upstreamSource": "In-house Storage Access Framework & Local Sandbox Playback (NOOR Engineering)",
    "author": "NOOR Engineering Team",
    "license": "Proprietary In-House Architecture (Zero Bundled Audio)",
    "commercialRedistribution": True,
    "offlineBundling": True,
    "modificationPermitted": True,
    "clearanceStatus": "CLEARED",
    "notes": "Bring-Your-Own-Audio architecture. Zero copyrighted Adhan recordings bundled in binary. User-selected local audio file copied via SAF into private internal app storage with zero network upload or telemetry. Third-party candidate audio recordings remain excluded fail-closed."
}

filtered_assets.append(new_entry)
data['assets'] = filtered_assets

with open(path, 'w', encoding='utf-8') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write('\n')

print("UPDATED CONTENT_SOURCES")
