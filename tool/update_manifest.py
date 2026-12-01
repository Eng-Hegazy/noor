path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/licenses/quran-recitations-verified-manifest.json'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

target = '"developerIndemnity": "Section 9: Developer defends, indemnifies, and holds harmless QF, its affiliates, directors, and employees against any third-party claims arising from developer application or content misuse.",'
replacement = target + '\n    "attributionRequirement": "Section 3.1 & 2.2: Developer must credit Quran Foundation in a reasonably accessible place in the Application or its associated credits, and must not mislead users about the source.",'

if target in c:
    c = c.replace(target, replacement, 1)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(c)
    print("Updated manifest successfully!")
else:
    print("Target not found in manifest")
