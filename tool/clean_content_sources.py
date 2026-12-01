import json

path = "c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/content-sources.json"
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)

for item in data.get("evaluatedLicensingCandidates", []):
    cand = item.get("candidate", "")
    if "Al-Minshawi" in cand:
        item["authorOrRightsHolder"] = "Master rights holder / producer: Unknown / Unverified"
        item["licenseType"] = "Master sound recording rights unresolved; no redistribution license located"
        item["quotedLicenseClause"] = "Master phonogram chain of title, production dates, and exact copyright status are unverified by primary documentation in this audit. Claims regarding specific broadcasters or specific expiry years are unverified without primary contract or archive evidence. This audit is a software licensing audit, not a legal opinion."
        item["attributionRequirement"] = "N/A (withheld from UI)."
        item["restrictionsOrUncertainties"] = "Master sound recording rights unresolved; EveryAyah operates as an informal repository without redistribution warranties. Excluded from selectable reciters; playback throws AudioLicensingException fail-closed. Software licensing audit, not a legal opinion."
        item["classification"] = "UNRESOLVED RECORDING RIGHTS — DISABLED FROM PLAYBACK AND SELECTION"
    elif "Al-Husary" in cand:
        item["authorOrRightsHolder"] = "Master rights holder / producer: Unknown / Unverified"
        item["licenseType"] = "Master sound recording rights unresolved; no redistribution license located"
        item["quotedLicenseClause"] = "Master phonogram chain of title, production dates, and exact copyright status are unverified by primary documentation in this audit. Claims regarding specific broadcasters or specific expiry years are unverified without primary contract or archive evidence. This audit is a software licensing audit, not a legal opinion."
        item["attributionRequirement"] = "N/A (withheld from UI)."
        item["restrictionsOrUncertainties"] = "Master sound recording rights unresolved; EveryAyah operates as an informal repository without redistribution warranties. Excluded from selectable reciters; playback throws AudioLicensingException fail-closed. Software licensing audit, not a legal opinion."
        item["classification"] = "UNRESOLVED RECORDING RIGHTS — DISABLED FROM PLAYBACK AND SELECTION"
    elif "Abdulbasit Abdulsamad" in cand:
        item["authorOrRightsHolder"] = "Master rights holder / producer: Unknown / Unverified"
        item["licenseType"] = "Master sound recording rights unresolved; no redistribution license located"
        item["quotedLicenseClause"] = "Master phonogram chain of title, production dates, and exact copyright status are unverified by primary documentation in this audit. Claims regarding specific broadcasters or specific expiry years are unverified without primary contract or archive evidence. This audit is a software licensing audit, not a legal opinion."
        item["attributionRequirement"] = "N/A (withheld from UI)."
        item["restrictionsOrUncertainties"] = "Master sound recording rights unresolved; EveryAyah operates as an informal repository without redistribution warranties. Excluded from selectable reciters; playback throws AudioLicensingException fail-closed. Software licensing audit, not a legal opinion."
        item["classification"] = "UNRESOLVED RECORDING RIGHTS — DISABLED FROM PLAYBACK AND SELECTION"

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print("Updated content-sources.json successfully")
