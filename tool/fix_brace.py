with open('lib/features/quran/application/quran_audio_controller.dart', 'r', encoding='utf-8') as f:
    lines = f.readlines()

new_lines = []
for i, l in enumerate(lines):
    if i == 659 and l.strip() == '}':
        continue
    new_lines.append(l)

with open('lib/features/quran/application/quran_audio_controller.dart', 'w', encoding='utf-8') as f:
    f.writelines(new_lines)

print('Fixed extra brace in quran_audio_controller.dart')
