import socket
import ssl
import urllib.request
import sys

sys.stdout.reconfigure(encoding='utf-8')

urls = [
    # Host root
    "http://download.qurancomplex.gov.sa/",
    "https://download.qurancomplex.gov.sa/",
    # Bulk archives and sample files for 9 developer portal editions
    "http://download.qurancomplex.gov.sa/new-sounds/huthify-01/hafs/huthify-sura.rar",
    "https://download.qurancomplex.gov.sa/new-sounds/huthify-01/hafs/sura/10-001D00-A01.mp3",
    "http://download.qurancomplex.gov.sa/new-sounds/huthify-01/shuba/%D8%A7%D9%84%D8%AD%D8%B0%D9%8A%D9%81%D9%8A-%D8%B4%D8%B9%D8%A8%D8%A9-%D8%B3%D9%88%D8%B1.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/huthify-01/qaloon/huthify-qaloon-sura.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/almoaiqly/almoaiqly-sura.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/ayyoub/ayyoub-sura.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/almuhanna/almuhanna-sura.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/alakhdar/alakhdar-sura.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/alsiddeeqy/alsiddeeqy-sura.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/aljuhani/aljuhani-sura.rar",
    # Historical studio release candidate paths (kfq-structure)
    "http://download.qurancomplex.gov.sa/new-sounds/basfar/basfar-sura.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/hafiz/hafiz-sura.rar",
    "http://download.qurancomplex.gov.sa/new-sounds/dossari/dossari-sura.rar",
    # Complex structure reference page
    "http://qurancomplex.gov.sa/en/kfgqpc/kfq-structure/",
    "https://qurancomplex.gov.sa/en/kfgqpc/kfq-structure/",
]

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

print(f"Testing {len(urls)} URLs against download.qurancomplex.gov.sa and qurancomplex.gov.sa (timeout=4s)...")

for u in urls:
    req = urllib.request.Request(
        u,
        headers={"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"}
    )
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=4) as resp:
            print(f"[SUCCESS {resp.status}]: {u}")
    except Exception as e:
        print(f"[FAIL]: {u} -> {e}")
