import json

with open('licenses/quran-recitations-verified-manifest.json', 'r', encoding='utf-8') as f:
    manifest = json.load(f)

# Keep only anas_adam_cc_by_sa
filtered_reciters = [
    r for r in manifest.get('reciters', [])
    if r.get('reciterId') == 'anas_adam_cc_by_sa'
]

manifest['reciters'] = filtered_reciters
manifest['notes'] = "Anasskoko (Anas Adam) is NOOR's sole active Quran reciter. 27 Surahs verified file-by-file on Wikimedia Commons under CC BY-SA 4.0 as own work. Partial collection honestly documented."

with open('licenses/quran-recitations-verified-manifest.json', 'w', encoding='utf-8') as f:
    json.dump(manifest, f, indent=2, ensure_ascii=False)

print(f"Verified manifest updated: {len(filtered_reciters)} reciter(s), {len(filtered_reciters[0]['recordings'])} recordings.")
