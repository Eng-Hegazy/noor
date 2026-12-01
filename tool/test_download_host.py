import urllib.request
import ssl
import socket
import sys

sys.stdout.reconfigure(encoding='utf-8')

hosts = ['download.qurancomplex.gov.sa', 'qurancomplex.gov.sa', 'qc-dev.qurancomplex.gov.sa']
for h in hosts:
    try:
        ip = socket.gethostbyname(h)
        print(f'{h} -> {ip}')
    except Exception as e:
        print(f'{h} -> DNS error: {e}')

urls_to_test = [
    'https://download.qurancomplex.gov.sa/',
    'http://download.qurancomplex.gov.sa/',
    'https://download.qurancomplex.gov.sa/new-sounds/',
    'http://download.qurancomplex.gov.sa/new-sounds/',
    'https://download.qurancomplex.gov.sa/new-sounds/huthify-01/hafs/sura/10-001D00-A01.mp3',
    'http://download.qurancomplex.gov.sa/new-sounds/huthify-01/hafs/sura/10-001D00-A01.mp3',
    'https://download.qurancomplex.gov.sa/new-sounds/huthify-01/hafs/huthify-sura.rar',
    'http://download.qurancomplex.gov.sa/new-sounds/huthify-01/hafs/huthify-sura.rar',
    'https://qurancomplex.gov.sa/en/kfgqpc/kfq-structure/',
    'http://qurancomplex.gov.sa/en/kfgqpc/kfq-structure/',
    'https://qurancomplex.gov.sa/quran-audios/',
    'http://qurancomplex.gov.sa/quran-audios/'
]

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

for u in urls_to_test:
    req = urllib.request.Request(u, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=7) as resp:
            headers = dict(resp.getheaders())
            print(f'SUCCESS [{resp.status}]: {u}')
            ct = headers.get('Content-Type')
            cl = headers.get('Content-Length')
            srv = headers.get('Server')
            print(f'   Content-Type: {ct}, Content-Length: {cl}, Server: {srv}')
    except Exception as e:
        print(f'FAIL: {u} -> {e}')
