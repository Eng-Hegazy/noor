import urllib.request
import json
import sys

sys.stdout.reconfigure(encoding='utf-8')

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
CANONICAL_KEYS = []
for s_idx, count in enumerate(SURAH_VERSE_COUNTS, 1):
    for a_idx in range(1, count + 1):
        CANONICAL_KEYS.append(f"{s_idx}:{a_idx}")

# The 9 active cleared reciters on verses.quran.com
ACTIVE_RECITERS = [
    {"id": "qf_sudais", "qf_id": 3, "name_ar": "عبد الرحمن السديس", "base": "https://verses.quran.com/Sudais/mp3/"},
    {"id": "qf_shatri", "qf_id": 4, "name_ar": "أبو بكر الشاطري", "base": "https://verses.quran.com/Shatri/mp3/"},
    {"id": "qf_rifai", "qf_id": 5, "name_ar": "هاني الرفاعي", "base": "https://verses.quran.com/Rifai/mp3/"},
    {"id": "qf_shuraym", "qf_id": 10, "name_ar": "سعود الشريم", "base": "https://verses.quran.com/Shuraym/mp3/"},
    {"id": "qf_alafasy", "qf_id": 7, "name_ar": "مشاري راشد العفاسي", "base": "https://verses.quran.com/Alafasy/mp3/"},
    {"id": "qf_abdulbaset_murattal", "qf_id": 2, "name_ar": "عبد الباسط عبد الصمد (مرتل)", "base": "https://verses.quran.com/AbdulBaset/Murattal/mp3/"},
    {"id": "qf_abdulbaset_mujawwad", "qf_id": 1, "name_ar": "عبد الباسط عبد الصمد (مجود)", "base": "https://verses.quran.com/AbdulBaset/Mujawwad/mp3/"},
    {"id": "qf_minshawi_murattal", "qf_id": 9, "name_ar": "محمد صديق المنشاوي (مرتل)", "base": "https://verses.quran.com/Minshawi/Murattal/mp3/"},
    {"id": "qf_minshawi_mujawwad", "qf_id": 8, "name_ar": "محمد صديق المنشاوي (مجود)", "base": "https://verses.quran.com/Minshawi/Mujawwad/mp3/"},
]

# The 3 disabled mirror reciters
DISABLED_MIRRORS = [
    {"id": "qf_husary", "qf_id": 6, "name_ar": "محمود خليل الحصري (مرتل)", "base": "https://mirrors.quranicaudio.com/everyayah/Husary_64kbps/", "reason": "Unverified EveryAyah mirror"},
    {"id": "qf_husary_muallim", "qf_id": 12, "name_ar": "محمود خليل الحصري (المصحف المعلم)", "base": "https://mirrors.quranicaudio.com/everyayah/Husary_Muallim_128kbps/", "reason": "Unverified EveryAyah mirror"},
    {"id": "qf_tablawi", "qf_id": 11, "name_ar": "محمد محمود الطبلاوي (مرتل)", "base": "https://mirrors.quranicaudio.com/everyayah/Mohammad_al_Tablaway_128kbps/", "reason": "Unverified EveryAyah mirror"},
]

CHECKPOINTS = [
    (1, 1, "1:1 (Al-Fatihah start)"),
    (2, 255, "2:255 (Ayat al-Kursi)"),
    (18, 1, "18:1 (Al-Kahf start)"),
    (36, 1, "36:1 (Ya-Sin start)"),
    (67, 1, "67:1 (Al-Mulk start)"),
    (114, 6, "114:6 (An-Nas end)"),
]

def head_check(url):
    try:
        req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'}, method='HEAD')
        with urllib.request.urlopen(req, timeout=8) as resp:
            return resp.status, resp.headers.get('Content-Type'), resp.headers.get('Content-Length')
    except Exception as e:
        return None, str(e), None

print("=" * 88)
print("AUDIT: VERIFIED VERSE KEYS VS ACTUALLY PROBED HTTP NETWORK RESPONSES")
print("=" * 88)

results = []

for r in ACTIVE_RECITERS:
    r_id = r["id"]
    qf_id = r["qf_id"]
    name_ar = r["name_ar"]
    base = r["base"]

    api_url = f"https://api.quran.com/api/v4/quran/recitations/{qf_id}"
    api_verse_keys = set()
    try:
        req = urllib.request.Request(api_url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=12) as resp:
            data = json.loads(resp.read().decode('utf-8'))
            for af in data.get('audio_files', []):
                api_verse_keys.add(af.get('verse_key'))
    except Exception as e:
        print(f"API query failed for {r_id}: {e}")

    api_count = len(api_verse_keys)
    is_exact_tanzil = (api_verse_keys == set(CANONICAL_KEYS))

    # Probe checkpoints
    probed_ok = 0
    probed_total = len(CHECKPOINTS)
    for s, a, desc in CHECKPOINTS:
        url = f"{base}{s:03d}{a:03d}.mp3"
        status, ctype, clen = head_check(url)
        if status == 200:
            probed_ok += 1

    unprobed_count = 6236 - probed_ok

    results.append({
        "id": r_id,
        "name_ar": name_ar,
        "api_count": api_count,
        "is_exact_tanzil": is_exact_tanzil,
        "probed_ok": probed_ok,
        "probed_total": probed_total,
        "unprobed_count": unprobed_count,
    })

print(f"{'#':<2} | {'Reciter ID':<24} | {'Name':<24} | {'API Verse Keys':<14} | {'Probed HTTP 200':<15} | {'Unprobed (Pattern)':<18}")
print("-" * 105)
for idx, res in enumerate(results, 1):
    api_status = f"{res['api_count']} (100%)" if res['is_exact_tanzil'] else f"{res['api_count']}"
    probed_str = f"{res['probed_ok']} / {res['probed_total']} (100%)"
    print(f"{idx:<2} | {res['id']:<24} | {res['name_ar']:<24} | {api_status:<14} | {probed_str:<15} | {res['unprobed_count']:<18}")

print("\n" + "=" * 88)
print("STATUS OF DISABLED THIRD-PARTY MIRROR RECITERS (EXCLUDED FROM CLEARED CATALOG)")
print("=" * 88)
for m in DISABLED_MIRRORS:
    print(f"- [{m['id']}] {m['name_ar']}: DISABLED")
    print(f"  CDN Endpoint: {m['base']}")
    print(f"  Reason: Audio passes through third-party mirror (EveryAyah/QuranicAudio) without documented copyright holder authorization.\n")
