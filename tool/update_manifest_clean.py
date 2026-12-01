import json

path = "c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/quran-recitations-verified-manifest.json"
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)

qf = data.get("quranFoundationApiIntegration", {})
for r in qf.get("reciters", []):
    r["clearanceStatus"] = "GATED_UNVERIFIED — STRICTLY DISABLED FROM PLAYBACK AND SELECTION"
    r["finalAppStatus"] = "DISABLED AND GATED — UNVERIFIED MASTER SOUND RECORDING RIGHTS (EXCLUDED FROM ACTIVE RECITERS; PLAYBACK THROWS AudioLicensingException)"
    r["permittedUse"] = "Disabled from in-app selection and streaming fail-closed pending written master recording rights clearance."
    if "Egyptian Radio" in r.get("upstreamRightsHolder", "") or "ERTU" in r.get("upstreamRightsHolder", "") or "Sono Cairo" in r.get("upstreamRightsHolder", ""):
        r["upstreamRightsHolder"] = "Master rights holder / producer: Unknown / Unverified by primary documentation in this audit"

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print("Updated quran-recitations-verified-manifest.json successfully")
