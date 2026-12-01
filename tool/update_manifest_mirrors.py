import json

manifest_path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/quran-recitations-verified-manifest.json'
with open(manifest_path, 'r', encoding='utf-8') as f:
    data = json.load(f)

qf_integration = data.get('quranFoundationApiIntegration', {})

# The key is 'reciters'
all_recitations = qf_integration.get('reciters', [])
cleared_9 = []
disabled_mirrors = []

for r in all_recitations:
    if r.get('reciterId') in ['qf_husary', 'qf_husary_muallim', 'qf_tablawi']:
        disabled_mirrors.append({
            **r,
            "status": "DISABLED_UNVERIFIED_MIRROR",
            "reason": "Audio routes to third-party mirror (mirrors.quranicaudio.com/everyayah/) without documented copyright holder authorization."
        })
    else:
        cleared_9.append(r)

qf_integration['reciters'] = cleared_9
qf_integration['disabledUnverifiedMirrorRecitations'] = disabled_mirrors

# Remove old temporary keys if any
if 'activeClearedRecitations' in qf_integration:
    del qf_integration['activeClearedRecitations']

qf_integration['termsScope'] = (
    "Section 2.1 & 2.2: Non-exclusive permission to display and stream qualifying QF Content inside NOOR "
    "end-user application only within terms actual scope. Crucially, QF Developer Terms do NOT independently "
    "prove recordings or reciters are free of third-party rights claims, as QF does not warrant underlying broadcast rights."
)
qf_integration['asIsWarrantyDisclaimer'] = (
    "Section 8.1: 'THE APIS AND QF CONTENT ARE PROVIDED \"AS IS\" WITHOUT WARRANTY OF ANY KIND. "
    "QF DISCLAIMS ALL WARRANTIES, EXPRESS OR IMPLIED, INCLUDING MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, "
    "NON-INFRINGEMENT, AND ACCURACY.' Content cannot be claimed as '100% legally cleared' or risk-free."
)
qf_integration['developerIndemnity'] = (
    "Section 9: Developer defends, indemnifies, and holds harmless QF, its affiliates, directors, and "
    "employees against any third-party claims arising from developer application or content misuse."
)
qf_integration['attributionDistinction'] = (
    "Section 3.1 & 2.2: Terms mandate attribution for social-media videos (2.2) and bundled fonts/images (3.1), "
    "and prohibit misleading users about data provenance (3.1). Audio player attribution is rendered as an "
    "engineering and ethical best practice to ensure transparency, distinguished from a literal contract clause specific to audio streaming."
)
qf_integration['architectureAndCredentials'] = (
    "Direct CDN media streaming URLs (verses.quran.com) via local compiled catalog. NOOR does NOT query the "
    "new QF REST API (apis.quran.foundation/content/api/v4) at runtime. Zero client secrets, private keys, or API tokens embedded in APK."
)

data['quranFoundationApiIntegration'] = qf_integration

with open(manifest_path, 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("Updated manifest successfully!")
print(f"Cleared reciters: {len(cleared_9)}")
print(f"Disabled mirror reciters: {len(disabled_mirrors)}")
