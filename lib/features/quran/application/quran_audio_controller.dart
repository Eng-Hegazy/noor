import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../services/audio/audio_providers.dart';

class QuranAudioState {
  const QuranAudioState({
    this.currentSurahNumber,
    this.reciterId = 'husary',
    this.reciterName = 'Mahmoud Khalil Al-Husary (محمود خليل الحصري)',
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
    this.isPanelVisible = false,
  });

  final int? currentSurahNumber;
  final String reciterId;
  final String reciterName;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final String? errorMessage;
  final bool isPanelVisible;

  QuranAudioState copyWith({
    int? currentSurahNumber,
    String? reciterId,
    String? reciterName,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    bool? isPanelVisible,
  }) {
    return QuranAudioState(
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      reciterId: reciterId ?? this.reciterId,
      reciterName: reciterName ?? this.reciterName,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: errorMessage,
      isPanelVisible: isPanelVisible ?? this.isPanelVisible,
    );
  }
}

class QuranAudioController extends StateNotifier<QuranAudioState> {
  QuranAudioController(this._ref) : super(const QuranAudioState()) {
    _initSubscriptions();
  }

  final Ref _ref;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;

  void _initSubscriptions() {
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      _playerStateSub = playbackService.playerStateStream.listen((playerState) {
        final isPlaying = playerState.playing;
        final processingState = playerState.processingState;
        final isLoading = processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering;

        state = state.copyWith(
          isPlaying: isPlaying && processingState != ProcessingState.completed,
          isLoading: isLoading,
        );
      });

      _positionSub = playbackService.positionStream.listen((pos) {
        state = state.copyWith(position: pos);
      });

      _durationSub = playbackService.durationStream.listen((dur) {
        if (dur != null) {
          state = state.copyWith(duration: dur);
        }
      });
    } catch (_) {}
  }

  Future<void> playSurah(int surahNumber) async {
    state = state.copyWith(
      currentSurahNumber: surahNumber,
      isLoading: true,
      isPanelVisible: true,
      errorMessage: null,
    );

    try {
      final audioProv = _ref.read(audioProvider);
      final playbackService = _ref.read(audioPlaybackServiceProvider);

      final isCached = await audioProv.isDownloaded(
        reciterId: state.reciterId,
        surahNumber: surahNumber,
      );

      if (isCached) {
        final localPath = await audioProv.downloadSurahAudio(
          reciterId: state.reciterId,
          surahNumber: surahNumber,
        );
        await playbackService.play(localPath);
      } else {
        final url = await audioProv.getAudioUrl(
          reciterId: state.reciterId,
          surahNumber: surahNumber,
        );
        await playbackService.playUrl(url);
      }

      state = state.copyWith(isLoading: false, isPlaying: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isPlaying: false,
        errorMessage: 'تعذر تشغيل التلاوة. يرجى التحقق من اتصال الإنترنت.',
      );
    }
  }

  Future<void> togglePlayPause(int surahNumber) async {
    final playbackService = _ref.read(audioPlaybackServiceProvider);
    if (state.currentSurahNumber == surahNumber && state.isPlaying) {
      await playbackService.pause();
      state = state.copyWith(isPlaying: false);
    } else if (state.currentSurahNumber == surahNumber && !state.isPlaying && state.duration > Duration.zero) {
      if (playbackService.isPlaying) {
        await playbackService.pause();
        state = state.copyWith(isPlaying: false);
      } else {
        // Resume
        await playSurah(surahNumber);
      }
    } else {
      await playSurah(surahNumber);
    }
  }

  Future<void> seek(Duration position) async {
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      await playbackService.seek(position);
      state = state.copyWith(position: position);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      await playbackService.stop();
      state = state.copyWith(isPlaying: false, position: Duration.zero);
    } catch (_) {}
  }

  void hidePanel() {
    state = state.copyWith(isPanelVisible: false);
  }

  void setReciter(String reciterId, String reciterName) {
    if (state.reciterId == reciterId) return;
    stop();
    state = state.copyWith(reciterId: reciterId, reciterName: reciterName);
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    super.dispose();
  }
}

final quranAudioControllerProvider =
    StateNotifierProvider<QuranAudioController, QuranAudioState>((ref) {
  return QuranAudioController(ref);
});
