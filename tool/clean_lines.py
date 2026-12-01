with open('lib/services/audio/default_audio_provider.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

cleaned = []
skip = 0
for i, l in enumerate(lines):
    if "final paddedSurah = surahNumber.toString().padLeft(3, '0');" in l and lines[i-1].strip() == '}':
        skip = 3
    if skip > 0:
        skip -= 1
        continue
    cleaned.append(l)

with open('lib/services/audio/default_audio_provider.dart', 'w', encoding='utf-8') as f:
    f.writelines(cleaned)

print('Cleaned duplicate lines successfully')
