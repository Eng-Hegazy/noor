import json

path = r'c:\noor3\noor-flutter-scaffold-fixed\noor\licenses\content-sources.json'
with open(path, 'r', encoding='utf-8') as f:
    data = json.load(f)

full_grant_ar = (
    "بناء على موافقة معالي وزير الشؤون الإسلامية والدعوة والإرشاد، المشرف العام على مجمع الملك فهد لطباعة المصحف الشريف، "
    "يتشـرَّف المجمع بإتاحة النسخ الرقمية من التلاوات الصوتية المدرجة في هذه الصفحة للاستخدام العام مجاناً في التطبيقات "
    "الحاسوبية ومواقع وقنوات البث الإذاعي، ومواقع الإنترنت، وأعمال الجهات الحكومية والجهات والمؤسسات الخاصة وغيرها، "
    "وذلك داخل المملكة العربية السعودية وخارجها. والمجمع ليس مسؤولاً عن الأخطاء الفنية، أو البرمجية التي تحدُثُ من استخدام النسخة المذكورة. "
    "نسأل الله أن ينفع المسلمين بهذا العمل المبارك."
)

full_grant_en = (
    "Based on the approval of His Excellency the Minister of Islamic Affairs, Dawah and Guidance, General Supervisor of the King Fahd Glorious Quran Printing Complex, "
    "the Complex is honoured to make the digital copies of the audio recitations listed on this page available free of charge for public use in computer applications, "
    "websites, radio broadcast stations and channels, internet websites, and works of government bodies, private institutions, and others, inside and outside the Kingdom of Saudi Arabia. "
    "The Complex is not responsible for technical or software errors that occur from using the aforementioned copy. We ask Allah to benefit Muslims through this blessed work."
)

for asset in data.get('contentAssets', []):
    if 'King Fahd Glorious Quran Printing Complex' in asset.get('filePath', ''):
        asset['officialPermissionTextArabic'] = full_grant_ar
        asset['officialPermissionTextEnglish'] = full_grant_en
        asset['notes'] = (
            "Official public grant verified from official portal usage rights section: " + full_grant_ar + " "
            "Technical investigation reveals origin host IP 66.9.131.70 drops incoming TCP connections on ports 80/443 from non-KSA networks (firewall/geofencing timeout at hop 12). "
            "KFGQPC does not operate a global CDN. Media files reside on download.qurancomplex.gov.sa/new-sounds/. "
            "Inventory is classified as UNRESOLVED pending live server query. "
            "Captured official portal listing documents 9 editions across 7 unique reciters: "
            "5 Hafs editions (Ali Al-Hudhaify, Maher Al-Muaiqly, Muhammad Ayyub, Khalid Al-Muhanna, Ibrahim Al-Akhdar), "
            "Ali Al-Hudhaify in Shu'bah, Ali Al-Hudhaify in Qalun, Uthman Al-Siddiqi in Al-Susi, and Abdullah bin Awad Al-Juhani in Ad-Duri. "
            "Archival physical recordings not on portal (Basfar [Hafs], Hafiz [Hafs], Al-Dawsari [Warsh]) are kept strictly separate. "
            "114-surah coverage and working endpoints are NOT inferred. "
            "Kept strictly disabled from selection and playback fail-closed (clearedReciters is empty). "
            "Unit tests validate catalog structure only and do not prove audio endpoints work."
        )

for cand in data.get('evaluatedLicensingCandidates', []):
    if 'King Fahd Glorious Quran Printing Complex' in cand.get('candidate', ''):
        cand['quotedLicenseClause'] = full_grant_ar + " (" + full_grant_en + ")"
        cand['restrictionsOrUncertainties'] = (
            "Permission verified from official portal. Origin host 66.9.131.70 drops TCP 80/443 traffic from non-KSA IP addresses. "
            "KFGQPC does not operate a global CDN; media files reside on download.qurancomplex.gov.sa/new-sounds/. "
            "Inventory is classified as UNRESOLVED pending live server query: captured listing documents 9 editions across 7 unique reciters "
            "(5 Hafs editions [Hudhaify, Muaiqly, Muhammad Ayyub, Khalid Al-Muhanna, Ibrahim Al-Akhdar], Hudhaify/Shu'bah, Hudhaify/Qalun, Al-Siddiqi/Susi, Al-Juhani/Duri), "
            "with separate archival recordings not on portal (Basfar, Hafiz, Al-Dawsari). "
            "114-surah coverage and working endpoints are NOT inferred. Catalog remains feature-gated fail-closed with 0 selectable/playable reciters. "
            "Unit tests validate catalog structure only and do not prove endpoints work. "
            "Transient buffering is a technical inference; permanent offline downloads remain disabled pending explicit confirmation."
        )
        cand['classification'] = "PERMISSION_IDENTIFIED_INVENTORY_UNRESOLVED_ENDPOINTS_UNVERIFIED — FEATURE_GATED_FAIL_CLOSED"

with open(path, 'w', encoding='utf-8', newline='\r\n') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write('\r\n')

print('Updated content-sources.json successfully with full grant text')
