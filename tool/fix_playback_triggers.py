with open('lib/features/quran/presentation/screens/quran_reader_screen.dart', 'r', encoding='utf-8') as f:
    r = f.read()

old_reader_play = """                    } else {
                      audioCtrl.playAyah(_currentSurahNumber, 1);
                    }"""

new_reader_play = """                    } else {
                      if (ref.read(quranAudioControllerProvider).reciterId == AnasAdamCatalog.reciterId) {
                        audioCtrl.playFullSurah(_currentSurahNumber);
                      } else {
                        audioCtrl.playAyah(_currentSurahNumber, 1);
                      }
                    }"""

if old_reader_play in r:
    r = r.replace(old_reader_play, new_reader_play)
elif old_reader_play.replace('\n', '\r\n') in r:
    r = r.replace(old_reader_play.replace('\n', '\r\n'), new_reader_play.replace('\n', '\r\n'))

with open('lib/features/quran/presentation/screens/quran_reader_screen.dart', 'w', encoding='utf-8') as f:
    f.write(r)

# quran_audio_player_bar.dart
with open('lib/features/quran/presentation/widgets/quran_audio_player_bar.dart', 'r', encoding='utf-8') as f:
    b = f.read()

old_bar_play = "onTap: () => audioCtrl.togglePlayPauseAyah(surahNumber, currentAyah),"
new_bar_play = """onTap: () {
                  if (audioState.reciterId == 'anas_adam_cc_by_sa' || audioState.isFullSurahPlayback) {
                    audioCtrl.togglePlayPauseSurah(surahNumber);
                  } else {
                    audioCtrl.togglePlayPauseAyah(surahNumber, currentAyah);
                  }
                },"""

b = b.replace(old_bar_play, new_bar_play)

with open('lib/features/quran/presentation/widgets/quran_audio_player_bar.dart', 'w', encoding='utf-8') as f:
    f.write(b)

# quran_audio_controller.dart
with open('lib/features/quran/application/quran_audio_controller.dart', 'r', encoding='utf-8') as f:
    c = f.read()

old_ctrl_play = """  Future<void> togglePlayPause(int surahNumber, {int? maxAyahsInSurah}) async {
    if (state.isFullSurahPlayback) {
      await togglePlayPauseSurah(surahNumber);
    } else {
      final ayah = state.currentAyahNumber ?? 1;
      await togglePlayPauseAyah(surahNumber, ayah, maxAyahsInSurah: maxAyahsInSurah);
    }
  }"""

new_ctrl_play = """  Future<void> togglePlayPause(int surahNumber, {int? maxAyahsInSurah}) async {
    if (state.isFullSurahPlayback || state.reciterId == 'anas_adam_cc_by_sa') {
      await togglePlayPauseSurah(surahNumber);
    } else {
      final ayah = state.currentAyahNumber ?? 1;
      await togglePlayPauseAyah(surahNumber, ayah, maxAyahsInSurah: maxAyahsInSurah);
    }
  }"""

if old_ctrl_play in c:
    c = c.replace(old_ctrl_play, new_ctrl_play)
elif old_ctrl_play.replace('\n', '\r\n') in c:
    c = c.replace(old_ctrl_play.replace('\n', '\r\n'), new_ctrl_play.replace('\n', '\r\n'))

with open('lib/features/quran/application/quran_audio_controller.dart', 'w', encoding='utf-8') as f:
    f.write(c)

print('Updated playback triggers successfully')
