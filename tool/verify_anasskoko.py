import urllib.request
import urllib.parse
import json
import time

surah_map = {
    'سورة الفاتحة الكتاب.ogg': (1, 'Al-Fatiha', 'الفاتحة'),
    'سورة الحاقة.ogg': (69, 'Al-Haaqqah', 'الحاقة'),
    'سورة البلد ٩٠.ogg': (90, 'Al-Balad', 'البلد'),
    'سورة الشمس ٩١.ogg': (91, 'Ash-Shams', 'الشمس'),
    'سورة الليل ٩٢.ogg': (92, 'Al-Lail', 'الليل'),
    'سورة الضحى ٩٣.ogg': (93, 'Ad-Duhaa', 'الضحى'),
    'سورة الشرح٩٤.ogg': (94, 'Ash-Sharh', 'الشرح'),
    'سورة التين ٩٥.oga': (95, 'At-Tin', 'التين'),
    'سورة العلق ٩٦.ogg': (96, 'Al-Alaq', 'العلق'),
    'سورة القدر ٩٧.ogg': (97, 'Al-Qadr', 'القدر'),
    'سورة البينة ٩٨.ogg': (98, 'Al-Bayyinah', 'البينة'),
    'سورة الزلزلة.ogg': (99, 'Az-Zalzalah', 'الزلزلة'),
    'سورة العاديات ١٠٠.ogg': (100, 'Al-Aadiyat', 'العاديات'),
    'سورة القارعة ١٠١.ogg': (101, 'Al-Qaria', 'القارعة'),
    'سورة التكاثر ١٠٢.ogg': (102, 'At-Takathur', 'التكاثر'),
    'سورة العصر ١٠٣.ogg': (103, 'Al-Asr', 'العصر'),
    'سورة الهمزة ١٠٥.ogg': (104, 'Al-Humazah', 'الهمزة'),
    'سورة الفيل.ogg': (105, 'Al-Fil', 'الفيل'),
    'سورة قريش.ogg': (106, 'Quraysh', 'قريش'),
    'سورة الماعون.ogg': (107, 'Al-Maaoun', 'الماعون'),
    'سورة الكوثر.ogg': (108, 'Al-Kawthar', 'الكوثر'),
    'سورة الكا فرون.ogg': (109, 'Al-Kafiroon', 'الكافرون'),
    'سورة النّصر.ogg': (110, 'An-Nasr', 'النصر'),
    'سورة المسد.ogg': (111, 'Al-Masad', 'المسد'),
    'سورة الأخلاص.ogg': (112, 'Al-Ikhlas', 'الإخلاص'),
    'سورة الفلق.ogg': (113, 'Al-Falaq', 'الفلق'),
    'سورة النّاس.ogg': (114, 'An-Naas', 'الناس'),
}

quran_files = [f"File:{k}" for k in surah_map.keys()]

print(f"Checking {len(quran_files)} Quran files...")
headers = {'User-Agent': 'NoorAppLicensingAudit/1.0 (contact: info@noor.app)'}
results = []

for file_title in quran_files:
    raw_name = file_title.replace('File:', '')
    mapped = surah_map.get(raw_name)
    
    api_url = f'https://commons.wikimedia.org/w/api.php?action=query&titles={urllib.parse.quote(file_title)}&prop=imageinfo|categories&iiprop=url|user|size|mime|extmetadata&format=json'
    req = urllib.request.Request(api_url, headers=headers)
    with urllib.request.urlopen(req, timeout=15) as resp:
        data = json.loads(resp.read().decode('utf-8'))
        
    pages = data.get('query', {}).get('pages', {})
    for pid, pdata in pages.items():
        ii = pdata.get('imageinfo', [{}])[0]
        ext = ii.get('extmetadata', {})
        
        file_url = ii.get('url')
        description_url = ii.get('descriptionurl')
        user = ii.get('user')
        size = ii.get('size')
        mime = ii.get('mime')
        
        license_short = ext.get('LicenseShortName', {}).get('value', '')
        license_url = ext.get('LicenseUrl', {}).get('value', '')
        artist = ext.get('Artist', {}).get('value', '')
        credit = ext.get('Credit', {}).get('value', '')
        categories = [c.get('title') for c in pdata.get('categories', [])]
        
        url_status = None
        url_bytes = 0
        try:
            test_req = urllib.request.Request(file_url, headers=headers)
            test_req.get_method = lambda: 'HEAD'
            with urllib.request.urlopen(test_req, timeout=15) as test_resp:
                url_status = test_resp.status
                url_bytes = int(test_resp.headers.get('Content-Length', 0))
        except Exception as e:
            url_status = str(e)
            
        rec = {
            'file_title': file_title,
            'raw_name': raw_name,
            'surah_number': mapped[0] if mapped else None,
            'surah_name_en': mapped[1] if mapped else None,
            'surah_name_ar': mapped[2] if mapped else None,
            'user': user,
            'artist': artist,
            'credit': credit,
            'license_short': license_short,
            'license_url': license_url,
            'description_url': description_url,
            'direct_url': file_url,
            'mime': mime,
            'size': size,
            'url_test_status': url_status,
            'url_bytes': url_bytes,
            'categories': categories,
        }
        results.append(rec)
        s_num = rec['surah_number']
        print(f"Surah {s_num:3d}: User={user}, Lic={license_short}, HTTP={url_status}, Size={url_bytes}")
        time.sleep(0.3)

with open('anasskoko_verification_report.json', 'w', encoding='utf-8') as out:
    json.dump(results, out, indent=2, ensure_ascii=False)
print("Saved report to anasskoko_verification_report.json")
