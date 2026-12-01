import json

manifest_path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/quran-recitations-verified-manifest.json'
with open(manifest_path, 'r', encoding='utf-8') as f:
    data = json.load(f)

qf = data.get('quranFoundationApiIntegration', {})
print("Keys in quranFoundationApiIntegration:", list(qf.keys()))
for k, v in qf.items():
    if isinstance(v, list):
        print(f"List key '{k}': length {len(v)}")
