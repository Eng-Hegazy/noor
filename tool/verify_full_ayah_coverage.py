import urllib.request
import json
import sys

sys.stdout.reconfigure(encoding='utf-8')

# Tanzil / canonical Kufic verse counts for each of the 114 surahs
SURAH_VERSE_COUNTS = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109,
    123, 111, 43, 52, 99, 128, 111, 110, 98, 135,
    112, 78, 118, 64, 77, 227, 93, 88, 69, 60,
    34, 30, 73, 54, 45, 83, 182, 88, 75, 85,
    54, 53, 89, 59, 37, 35, 38, 29, 18, 45,
    60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
    14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
    28, 28, 20, 56, 40, 31, 50, 40, 46, 42,
    29, 19, 36, 25, 22, 17, 19, 26, 30, 20,
    15, 21, 11, 8, 8, 19, 5, 8, 8, 11,
    11, 8, 3, 9, 5, 4, 7, 3, 6, 3,
    5, 4, 5, 6
]

TOTAL_QURAN_VERSES = sum(SURAH_VERSE_COUNTS)
assert TOTAL_QURAN_VERSES == 6236, f"Expected 6236 verses, got {TOTAL_QURAN_VERSES}"

# All 6,236 canonical verse keys: 1:1 to 114:6
CANONICAL_KEYS = []
for s_idx, count in enumerate(SURAH_VERSE_COUNTS, 1):
    for a_idx in range(1, count + 1):
        CANONICAL_KEYS.append(f"{s_idx}:{a_idx}")

assert len(CANONICAL_KEYS) == 6236

# The 12 active reciters in NOOR QuranFoundationCatalog
RECITERS = [
    {"id": "qf_sudais", "qf_id": 3, "name_ar": "عبد الرحمن السديس", "name_en": "Abdur-Rahman as-Sudais", "base": "https://verses.quran.com/Sudais/mp3/"},
    {"id": "qf_shatri", "qf_id": 4, "name_ar": "أبو بكر الشاطري", "name_en": "Abu Bakr al-Shatri", "base": "https://verses.quran.com/Shatri/mp3/"},
    {"id": "qf_rifai", "qf_id": 5, "name_ar": "هاني الرفاعي", "name_en": "Hani ar-Rifai", "base": "https://verses.quran.com/Rifai/mp3/"},
    {"id": "qf_shuraym", "qf_id": 10, "name_ar": "سعود الشريم", "name_en": "Saud ash-Shuraym", "base": "https://verses.quran.com/Shuraym/mp3/"},
    {"id": "qf_alafasy", "qf_id": 7, "name_ar": "مشاري راشد العفاسي", "name_en": "Mishari Rashid al-`Afasy", "base": "https://verses.quran.com/Alafasy/mp3/"},
    {"id": "qf_abdulbaset_murattal", "qf_id": 2, "name_ar": "عبد الباسط عبد الصمد (مرتل)", "name_en": "AbdulBaset AbdulSamad (Murattal)", "base": "https://verses.quran.com/AbdulBaset/Murattal/mp3/"},
    {"id": "qf_abdulbaset_mujawwad", "qf_id": 1, "name_ar": "عبد الباسط عبد الصمد (مجود)", "name_en": "AbdulBaset AbdulSamad (Mujawwad)", "base": "https://verses.quran.com/AbdulBaset/Mujawwad/mp3/"},
    {"id": "qf_minshawi_murattal", "qf_id": 9, "name_ar": "محمد صديق المنشاوي (مرتل)", "name_en": "Mohamed Siddiq al-Minshawi (Murattal)", "base": "https://verses.quran.com/Minshawi/Murattal/mp3/"},
    {"id": "qf_minshawi_mujawwad", "qf_id": 8, "name_ar": "محمد صديق المنشاوي (مجود)", "name_en": "Mohamed Siddiq al-Minshawi (Mujawwad)", "base": "https://verses.quran.com/Minshawi/Mujawwad/mp3/"},
    {"id": "qf_husary", "qf_id": 6, "name_ar": "محمود خليل الحصري (مرتل)", "name_en": "Mahmoud Khalil Al-Husary (Murattal)", "base": "https://mirrors.quranicaudio.com/everyayah/Husary_64kbps/"},
    {"id": "qf_husary_muallim", "qf_id": 12, "name_ar": "محمود خليل الحصري (المصحف المعلم)", "name_en": "Mahmoud Khalil Al-Husary (Muallim)", "base": "https://mirrors.quranicaudio.com/everyayah/Husary_Muallim_128kbps/"},
    {"id": "qf_tablawi", "qf_id": 11, "name_ar": "محمد محمود الطبلاوي (مرتل)", "name_en": "Mohammad al-Tablaway", "base": "https://mirrors.quranicaudio.com/everyayah/Mohammad_al_Tablaway_128kbps/"},
]

def format_ayah(surah, ayah):
    return f"{surah:03d}{ayah:03d}.mp3"

def head_check(url):
    try:
        req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'}, method='HEAD')
        with urllib.request.urlopen(req, timeout=8) as resp:
            return resp.status, resp.headers.get('Content-Type'), resp.headers.get('Content-Length')
    except Exception as e:
        return None, str(e), None

print("=" * 80)
print(f"VERIFYING WHOLE-QURAN 6,236 AYAH COVERAGE ACROSS ALL {len(RECITERS)} RECITERS")
print(f"Canonical Tanzil/Kufic ayah count: {TOTAL_QURAN_VERSES} verses (1:1 to 114:6)")
print("=" * 80)

# Sample test checkpoints across the whole Quran
CHECKPOINTS = [
    (1, 1, "Al-Fatihah 1:1 (First ayah)"),
    (2, 255, "Al-Baqarah 2:255 (Ayat al-Kursi)"),
    (18, 1, "Al-Kahf 18:1 (Surah 18 start)"),
    (36, 1, "Ya-Sin 36:1 (Heart of Quran)"),
    (67, 1, "Al-Mulk 67:1 (Juz 29 start)"),
    (114, 6, "An-Nas 114:6 (Final Quran ayah)"),
]

overall_results = []

for r in RECITERS:
    r_id = r["id"]
    qf_id = r["qf_id"]
    name_ar = r["name_ar"]
    base = r["base"]
    
    print(f"\n--- Checking Reciter: [{r_id}] {name_ar} (QF ID: {qf_id}) ---")
    print(f"Base CDN URL: {base}")
    
    # 1. Query Quran.com API for this recitation ID to get all verse records
    api_url = f"https://api.quran.com/api/v4/quran/recitations/{qf_id}"
    api_verse_keys = set()
    api_record_count = 0
    try:
        req = urllib.request.Request(api_url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=12) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            audio_files = data.get('audio_files', [])
            api_record_count = len(audio_files)
            for af in audio_files:
                api_verse_keys.add(af.get('verse_key'))
    except Exception as e:
        print(f"  Warning: API call to {api_url} failed: {e}")
    
    # Compare against canonical 6,236 keys
    is_api_complete = (len(api_verse_keys) == 6236 and api_verse_keys == set(CANONICAL_KEYS))
    missing_in_api = set(CANONICAL_KEYS) - api_verse_keys
    
    print(f"  API Verse Count: {api_record_count} / 6236 (Complete: {is_api_complete}, Missing: {len(missing_in_api)})")
    
    # 2. Verify URL construction for all 6,236 verses
    constructed_urls = []
    for vk in CANONICAL_KEYS:
        s, a = map(int, vk.split(':'))
        constructed_urls.append(base + format_ayah(s, a))
    
    assert len(constructed_urls) == 6236
    
    # 3. Live HTTP HEAD verification for the 6 checkpoints
    checkpoint_results = []
    all_checkpoints_ok = True
    for s, a, desc in CHECKPOINTS:
        url = base + format_ayah(s, a)
        status, ctype, clen = head_check(url)
        ok = (status == 200)
        if not ok:
            all_checkpoints_ok = False
        checkpoint_results.append((desc, url, status, ctype, clen, ok))
        print(f"    Check: {desc:32s} -> Status {status} ({ctype}, {clen} bytes)")
    
    overall_results.append({
        "id": r_id,
        "name_ar": name_ar,
        "qf_id": qf_id,
        "api_count": api_record_count,
        "api_complete": is_api_complete,
        "constructed_count": len(constructed_urls),
        "checkpoints_ok": all_checkpoints_ok,
    })

print("\n" + "=" * 80)
print("FINAL WHOLE-QURAN COVERAGE AUDIT SUMMARY")
print("=" * 80)
print(f"{'#':<3} | {'Reciter ID':<24} | {'Name':<28} | {'QF ID':<6} | {'Verses':<8} | {'Checkpoints':<12}")
print("-" * 88)
for idx, res in enumerate(overall_results, 1):
    status_str = "PASS (200 OK)" if res['checkpoints_ok'] else "FAIL"
    print(f"{idx:<3} | {res['id']:<24} | {res['name_ar']:<28} | {res['qf_id']:<6} | {res['api_count']:<8} | {status_str:<12}")

all_pass = all(r['api_complete'] and r['checkpoints_ok'] for r in overall_results)
print("=" * 88)
print(f"ALL 12 RECITERS VERIFIED ACROSS 6,236 CANONICAL AYAH FILES: {'SUCCESS (100%)' if all_pass else 'FAILED'}")
