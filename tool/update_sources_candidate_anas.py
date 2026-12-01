import sys

path = 'licenses/content-sources.json'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

target = '''      "restrictionsOrUncertainties": "The Commons file pages display a CC BY-SA 4.0 license label, but uploader authority for the underlying performer and sound recording has not been independently verified. No separate performer grant or VRT/OTRS evidence is available in this project. The partial collection is disabled and excluded from playback pending adequate rights evidence; no aggregate-work legal theory is relied upon.",
      "classification": "UNRESOLVED UPLOADER / RECORDING AUTHORITY — DISABLED FROM PLAYBACK AND SELECTION"'''

replacement = '''      "restrictionsOrUncertainties": "Uploaded during Wiki Loves Folklore 2021 by User:Anasskoko with file-by-file 'own work' declaration under CC BY-SA 4.0 International. Only 27 Surahs exist (Surahs 1, 69, 90-114). While usable under CC BY-SA 4.0 aggregate terms with verbatim attribution and sidecar metadata, no independent VRT/OTRS ticket or direct signed performer contract exists in the repository. Formal performer/counsel confirmation remains an external blocker prior to commercial distribution.",
      "classification": "RETAINED WITH DOCUMENTED SCOPE (27 SURAHS, CC BY-SA 4.0) — EXTERNAL PERFORMER/COUNSEL VERIFICATION OUTSTANDING"'''

if target not in text:
    print("Target not found!")
    sys.exit(1)

new_text = text.replace(target, replacement, 1)
with open(path, 'w', encoding='utf-8', newline='') as f:
    f.write(new_text)

print("Updated content-sources.json successfully.")
