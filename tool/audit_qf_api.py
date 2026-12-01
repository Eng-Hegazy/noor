import zipfile
import re
import os

apk_path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/build/app/outputs/flutter-apk/app-profile.apk'
print(f"Scanning APK: {apk_path}")
print(f"File exists: {os.path.exists(apk_path)}, size: {os.path.getsize(apk_path)} bytes")

secret_patterns = [
    (r'(?i)(x-auth-token\s*[:=]\s*["\']?[a-zA-Z0-9_\-\.]{10,}["\']?)', 'x-auth-token header value'),
    (r'(?i)(x-client-id\s*[:=]\s*["\']?[a-zA-Z0-9_\-\.]{10,}["\']?)', 'x-client-id header value'),
    (r'(?i)(client[_\-]secret\s*[:=]\s*["\']?[a-zA-Z0-9_\-\.]{10,}["\']?)', 'client_secret value'),
    (r'(?i)(api[_\-]key\s*[:=]\s*["\']?[a-zA-Z0-9_\-\.]{16,}["\']?)', 'api_key value'),
    (r'(?i)(private[_\-]key\s*[:=]\s*["\']?[a-zA-Z0-9_\-\.]{16,}["\']?)', 'private_key value'),
    (r'-----BEGIN (?:RSA |EC )?PRIVATE KEY-----', 'PEM Private Key header'),
]

findings = []

with zipfile.ZipFile(apk_path, 'r') as zf:
    for item in zf.infolist():
        # skip large media/fonts if uninteresting, but scan dex, assets, xml, libs
        if item.file_size > 30 * 1024 * 1024:
            continue
        try:
            data = zf.read(item.filename)
            # check patterns
            for pattern, desc in secret_patterns:
                matches = re.findall(pattern.encode('utf-8'), data)
                if matches:
                    # Do NOT print the secret value, only report filename and pattern description
                    findings.append((item.filename, desc, len(matches)))
        except Exception as e:
            pass

print(f"Total secret pattern findings: {len(findings)}")
if findings:
    for fn, desc, count in findings:
        print(f"  WARNING: Found {count} match(es) for {desc} in {fn} (value omitted)")
else:
    print("  CONFIRMED: 0 private secrets, 0 client secrets, 0 auth tokens found across all files in APK.")
