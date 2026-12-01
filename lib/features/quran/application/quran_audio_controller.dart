import '../../../services/audio/default_audio_provider.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/audio/audio_providers.dart';

enum QuranAudioErrorType {
  noInternet,
  serverError,
  notFound,
  downloadInterrupted,
  insufficientStorage,
  playbackFailed,
  timeout,
  licensingBlocked,
}

enum QuranPlaybackStatus {
  idle,
  loading,
  buffering,
  playing,
  paused,
  completed,
  retrying,
  error,
}

class QuranAudioState {
  const QuranAudioState({
    this.status = QuranPlaybackStatus.idle,
    this.currentSurahNumber,
    this.currentAyahNumber,
    this.maxAyahsInSurah = 7,
    this.reciterId = 'minshawy',
    this.reciterName = 'Mohamed Siddiq Al-Minshawi',
    this.reciterNameArabic = 'محمد صديق المنشاوي (مرتل)',
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.repeatCount = 1,
    this.repeatTimesLeft = 1,
    this.repeatDelaySeconds = 0,
    this.isFullSurahPlayback = false,
    this.isWaitingRepeatDelay = false,
    this.autoAdvance = true,
    this.isOffline = false,
    this.downloadProgress,
    this.isDownloading = false,
    this.errorMessage,
    this.errorType,
    this.isPanelVisible = false,
  });

  final QuranPlaybackStatus status;

  final int? currentSurahNumber;
  final int? currentAyahNumber;
  final int maxAyahsInSurah;
  final String reciterId;
  final String reciterName;
  final String reciterNameArabic;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final double speed;
  final int repeatCount;
  final int repeatTimesLeft;
  final int repeatDelaySeconds;
  final bool isFullSurahPlayback;
  final bool isWaitingRepeatDelay;
  final bool autoAdvance;
  final bool isOffline;
  final double? downloadProgress;
  final bool isDownloading;
  final String? errorMessage;
  final QuranAudioErrorType? errorType;
  final bool isPanelVisible;

  QuranAudioState copyWith({
    QuranPlaybackStatus? status,
    int? currentSurahNumber,
    int? currentAyahNumber,
    int? maxAyahsInSurah,
    String? reciterId,
    String? reciterName,
    String? reciterNameArabic,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    double? speed,
    int? repeatCount,
    int? repeatTimesLeft,
    int? repeatDelaySeconds,
    bool? isFullSurahPlayback,
    bool? isWaitingRepeatDelay,
    bool? autoAdvance,
    bool? isOffline,
    double? downloadProgress,
    bool? isDownloading,
    String? errorMessage,
    QuranAudioErrorType? errorType,
    bool? isPanelVisible,
    bool clearError = false,
  }) {
    return QuranAudioState(
      status: status ?? this.status,
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      currentAyahNumber: currentAyahNumber ?? this.currentAyahNumber,
      maxAyahsInSurah: maxAyahsInSurah ?? this.maxAyahsInSurah,
      reciterId: reciterId ?? this.reciterId,
      reciterName: reciterName ?? this.reciterName,
      reciterNameArabic: reciterNameArabic ?? this.reciterNameArabic,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      repeatCount: repeatCount ?? this.repeatCount,
      repeatTimesLeft: repeatTimesLeft ?? this.repeatTimesLeft,
      repeatDelaySeconds: repeatDelaySeconds ?? this.repeatDelaySeconds,
      isFullSurahPlayback: isFullSurahPlayback ?? this.isFullSurahPlayback,
      isWaitingRepeatDelay: isWaitingRepeatDelay ?? this.isWaitingRepeatDelay,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      isOffline: isOffline ?? this.isOffline,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      isDownloading: isDownloading ?? this.isDownloading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorType: clearError ? null : (errorType ?? this.errorType),
      isPanelVisible: isPanelVisible ?? this.isPanelVisible,
    );
  }
}

class QuranAudioController extends StateNotifier<QuranAudioState> {
  QuranAudioController(this._ref) : super(const QuranAudioState()) {
    _initSubscriptions();
    _restoreSavedReciter();
  }

  final Ref _ref;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  Timer? _repeatTimer;

  int _sessionId = 0;

  Future<void> _restoreSavedReciter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString('default_reciter_id');
      if (savedId != null && savedId != state.reciterId) {
        final audioProv = _ref.read(audioProvider);
        final reciters = await audioProv.getAvailableReciters();
        final match = reciters.where((r) => r.id == savedId).firstOrNull;
        if (match != null) {
          setReciter(match.id, match.name, match.nameArabic);
        }
      }
    } catch (_) {}
  }

  void _initSubscriptions() {
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      _playerStateSub = playbackService.playerStateStream.listen((playerState) {
        final isPlaying = playerState.playing;
        final processingState = playerState.processingState;
        final isLoading = processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering;

        QuranPlaybackStatus status;
        if (processingState == ProcessingState.loading) {
          status = QuranPlaybackStatus.loading;
        } else if (processingState == ProcessingState.buffering) {
          status = QuranPlaybackStatus.buffering;
        } else if (processingState == ProcessingState.completed) {
          status = QuranPlaybackStatus.completed;
          _onAyahCompleted();
          return;
        } else if (isPlaying) {
          status = QuranPlaybackStatus.playing;
        } else {
          status = QuranPlaybackStatus.paused;
        }

        state = state.copyWith(
          status: status,
          isPlaying: isPlaying,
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

  void _onAyahCompleted() {
    _repeatTimer?.cancel();

    if (state.isFullSurahPlayback) {
      state = state.copyWith(
        status: QuranPlaybackStatus.completed,
        isPlaying: false,
        position: Duration.zero,
      );
      return;
    }

    if (state.repeatTimesLeft > 1 &&
        state.currentSurahNumber != null &&
        state.currentAyahNumber != null) {
      final nextRepeat = state.repeatTimesLeft - 1;
      final curSurah = state.currentSurahNumber!;
      final curAyah = state.currentAyahNumber!;
      final curMax = state.maxAyahsInSurah;
      final thisSession = _sessionId;

      if (state.repeatDelaySeconds > 0) {
        state = state.copyWith(
          repeatTimesLeft: nextRepeat,
          isWaitingRepeatDelay: true,
          status: QuranPlaybackStatus.paused,
          isPlaying: false,
        );
        _repeatTimer = Timer(Duration(seconds: state.repeatDelaySeconds), () {
          if (thisSession != _sessionId) return;
          state = state.copyWith(isWaitingRepeatDelay: false);
          playAyah(
            curSurah,
            curAyah,
            maxAyahsInSurah: curMax,
            resetRepeatCount: false,
          );
        });
      } else {
        state = state.copyWith(
          repeatTimesLeft: nextRepeat,
          isWaitingRepeatDelay: false,
        );
        playAyah(
          curSurah,
          curAyah,
          maxAyahsInSurah: curMax,
          resetRepeatCount: false,
        );
      }
    } else if (state.autoAdvance &&
        state.currentSurahNumber != null &&
        state.currentAyahNumber != null &&
        state.currentAyahNumber! < state.maxAyahsInSurah) {
      nextAyah();
    } else {
      state = state.copyWith(
        status: QuranPlaybackStatus.completed,
        isPlaying: false,
        position: Duration.zero,
        repeatTimesLeft: state.repeatCount,
        isWaitingRepeatDelay: false,
      );
    }
  }

  bool _isPermanentError(Object error) {
    final errStr = error.toString().toLowerCase();
    return errStr.contains('404') ||
        errStr.contains('not found') ||
        errStr.contains('invalid ayah') ||
        errStr.contains('nosuchfileexception') ||
        errStr.contains('licens');
  }

  Future<void> _loadAndStartPlayback(int surahNumber, int ayahNumber) async {
    final audioProv = _ref.read(audioProvider);
    final playbackService = _ref.read(audioPlaybackServiceProvider);

    final availableReciters = await audioProv.getAvailableReciters();
    final currentReciter = availableReciters.where((r) => r.id == state.reciterId).firstOrNull;
    if (currentReciter == null || !currentReciter.supportsAyahPlayback) {
      final fallbackReciter = availableReciters.firstWhere(
        (r) => r.supportsAyahPlayback,
        orElse: () => DefaultAudioProvider.minshawyReciter,
      );
      setReciter(fallbackReciter.id, fallbackReciter.name, fallbackReciter.nameArabic);
    }

    final isCached = await audioProv.isAyahDownloaded(
      reciterId: state.reciterId,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );

    state = state.copyWith(isOffline: isCached);
    await playbackService.setSpeed(state.speed);

    if (isCached) {
      final localPath = await audioProv.getAyahAudioUrl(
        reciterId: state.reciterId,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      );
      await playbackService.play(localPath);
    } else {
      final remoteUrl = await audioProv.getAyahAudioUrl(
        reciterId: state.reciterId,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      );
      await playbackService.playUrl(remoteUrl);
    }
  }

  /// Plays a specific verse in a surah.
  /// Includes session invalidation, timeout, and bounded retry.
  Future<void> playAyah(
    int surahNumber,
    int ayahNumber, {
    int? maxAyahsInSurah,
    bool resetRepeatCount = true,
    int retryAttempt = 0,
  }) async {
    _repeatTimer?.cancel();
    final thisSession = ++_sessionId;
    final maxAyahs = maxAyahsInSurah ?? state.maxAyahsInSurah;

    state = state.copyWith(
      status: retryAttempt > 0 ? QuranPlaybackStatus.retrying : QuranPlaybackStatus.loading,
      currentSurahNumber: surahNumber,
      currentAyahNumber: ayahNumber,
      maxAyahsInSurah: maxAyahs,
      isFullSurahPlayback: false,
      isWaitingRepeatDelay: false,
      isLoading: true,
      isPanelVisible: true,
      clearError: true,
      repeatTimesLeft: resetRepeatCount ? state.repeatCount : state.repeatTimesLeft,
    );

    try {
      await Future.any([
        _loadAndStartPlayback(surahNumber, ayahNumber),
        Future<void>.delayed(const Duration(seconds: 15), () {
          throw TimeoutException('Recitation loading timed out after 15 seconds');
        }),
      ]);

      if (thisSession != _sessionId) return;

      state = state.copyWith(
        status: QuranPlaybackStatus.playing,
        isLoading: false,
        isPlaying: true,
      );
    } catch (e) {
      if (thisSession != _sessionId) return;

      if (retryAttempt < 2 && !_isPermanentError(e)) {
        state = state.copyWith(
          status: QuranPlaybackStatus.retrying,
          isLoading: true,
          errorMessage: 'جاري إعادة محاولة الاتصال بالصوت...',
        );
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (thisSession != _sessionId) return;
        return playAyah(
          surahNumber,
          ayahNumber,
          maxAyahsInSurah: maxAyahs,
          resetRepeatCount: resetRepeatCount,
          retryAttempt: retryAttempt + 1,
        );
      }

      _handlePlaybackError(e);
    }
  }

  /// Plays an entire surah as full-surah continuous audio playback.
  Future<void> playFullSurah(int surahNumber, {int retryAttempt = 0}) async {
    _repeatTimer?.cancel();
    final thisSession = ++_sessionId;

    state = state.copyWith(
      status: retryAttempt > 0 ? QuranPlaybackStatus.retrying : QuranPlaybackStatus.loading,
      currentSurahNumber: surahNumber,
      currentAyahNumber: 1,
      isFullSurahPlayback: true,
      repeatCount: 1,
      repeatTimesLeft: 1,
      isWaitingRepeatDelay: false,
      isLoading: true,
      isPanelVisible: true,
      clearError: true,
    );

    try {
      final audioProv = _ref.read(audioProvider);
      final playbackService = _ref.read(audioPlaybackServiceProvider);

      final isCached = await audioProv.isDownloaded(
        reciterId: state.reciterId,
        surahNumber: surahNumber,
      );

      state = state.copyWith(isOffline: isCached);
      await playbackService.setSpeed(state.speed);

      final url = await audioProv.getAudioUrl(
        reciterId: state.reciterId,
        surahNumber: surahNumber,
      );

      if (isCached) {
        await playbackService.play(url);
      } else {
        await playbackService.playUrl(url);
      }

      if (thisSession != _sessionId) return;

      state = state.copyWith(
        status: QuranPlaybackStatus.playing,
        isLoading: false,
        isPlaying: true,
      );
    } catch (e) {
      if (thisSession != _sessionId) return;

      if (retryAttempt < 2 && !_isPermanentError(e)) {
        state = state.copyWith(
          status: QuranPlaybackStatus.retrying,
          isLoading: true,
          errorMessage: 'جاري إعادة محاولة الاتصال بالصوت...',
        );
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (thisSession != _sessionId) return;
        return playFullSurah(surahNumber, retryAttempt: retryAttempt + 1);
      }

      _handlePlaybackError(e);
    }
  }

  Future<void> retryCurrentAyah() async {
    if (state.currentSurahNumber != null && state.currentAyahNumber != null) {
      if (state.isFullSurahPlayback) {
        await playFullSurah(state.currentSurahNumber!);
      } else {
        await playAyah(
          state.currentSurahNumber!,
          state.currentAyahNumber!,
          maxAyahsInSurah: state.maxAyahsInSurah,
        );
      }
    }
  }

  /// Legacy support: playing an entire surah.
  Future<void> playSurah(int surahNumber, {int? maxAyahsInSurah}) async {
    await playFullSurah(surahNumber);
  }

  Future<void> pause() async {
    _repeatTimer?.cancel();
    _sessionId++;
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      await playbackService.pause();
      state = state.copyWith(
        status: QuranPlaybackStatus.paused,
        isPlaying: false,
        isWaitingRepeatDelay: false,
      );
    } catch (_) {}
  }

  Future<void> resume() async {
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      await playbackService.resume();
      state = state.copyWith(
        status: QuranPlaybackStatus.playing,
        isPlaying: true,
        isWaitingRepeatDelay: false,
      );
    } catch (_) {}
  }

  Future<void> togglePlayPause(int surahNumber, {int? maxAyahsInSurah}) async {
    if (state.isFullSurahPlayback || state.reciterId == 'anas_adam_cc_by_sa') {
      await togglePlayPauseSurah(surahNumber);
    } else {
      final ayah = state.currentAyahNumber ?? 1;
      await togglePlayPauseAyah(surahNumber, ayah, maxAyahsInSurah: maxAyahsInSurah);
    }
  }

  Future<void> togglePlayPauseSurah(int surahNumber) async {
    final isSameSurah = state.currentSurahNumber == surahNumber && state.isFullSurahPlayback;

    if (isSameSurah && state.isPlaying) {
      await pause();
    } else if (isSameSurah && !state.isPlaying && state.duration > Duration.zero) {
      await resume();
    } else {
      await playFullSurah(surahNumber);
    }
  }

  Future<void> togglePlayPauseAyah(
    int surahNumber,
    int ayahNumber, {
    int? maxAyahsInSurah,
  }) async {
    if (state.isFullSurahPlayback) {
      await playAyah(surahNumber, ayahNumber, maxAyahsInSurah: maxAyahsInSurah);
      return;
    }

    final playbackService = _ref.read(audioPlaybackServiceProvider);
    final isSameAyah = state.currentSurahNumber == surahNumber &&
        state.currentAyahNumber == ayahNumber;

    if (isSameAyah && state.isPlaying) {
      await pause();
    } else if (isSameAyah && !state.isPlaying && state.duration > Duration.zero) {
      state = state.copyWith(
        status: QuranPlaybackStatus.loading,
        isLoading: true,
      );
      try {
        await playbackService.resume();
        state = state.copyWith(
          status: QuranPlaybackStatus.playing,
          isLoading: false,
          isPlaying: true,
        );
      } catch (e) {
        _handlePlaybackError(e);
      }
    } else {
      await playAyah(surahNumber, ayahNumber, maxAyahsInSurah: maxAyahsInSurah);
    }
  }

  Future<void> nextAyah() async {
    if (state.currentSurahNumber == null || state.currentAyahNumber == null) return;
    if (state.currentAyahNumber! < state.maxAyahsInSurah) {
      await playAyah(
        state.currentSurahNumber!,
        state.currentAyahNumber! + 1,
        maxAyahsInSurah: state.maxAyahsInSurah,
      );
    }
  }

  Future<void> previousAyah() async {
    if (state.currentSurahNumber == null || state.currentAyahNumber == null) return;
    if (state.currentAyahNumber! > 1) {
      await playAyah(
        state.currentSurahNumber!,
        state.currentAyahNumber! - 1,
        maxAyahsInSurah: state.maxAyahsInSurah,
      );
    }
  }

  Future<void> setSpeed(double speed) async {
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      await playbackService.setSpeed(speed);
      state = state.copyWith(speed: speed);
    } catch (_) {}
  }

  void setRepeatCount(int count) {
    state = state.copyWith(
      repeatCount: count,
      repeatTimesLeft: count,
    );
  }

  void setRepeatDelaySeconds(int seconds) {
    state = state.copyWith(repeatDelaySeconds: seconds);
  }

  Future<void> seek(Duration position) async {
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      await playbackService.seek(position);
      state = state.copyWith(position: position);
    } catch (_) {}
  }

  Future<void> stop() async {
    _repeatTimer?.cancel();
    _sessionId++;
    try {
      final playbackService = _ref.read(audioPlaybackServiceProvider);
      await playbackService.stop();
      state = state.copyWith(
        status: QuranPlaybackStatus.idle,
        isPlaying: false,
        position: Duration.zero,
        repeatTimesLeft: state.repeatCount,
        isWaitingRepeatDelay: false,
      );
    } catch (_) {}
  }

  void hidePanel() {
    state = state.copyWith(isPanelVisible: false);
  }

  void showPanel() {
    state = state.copyWith(isPanelVisible: true);
  }

  void setReciter(String reciterId, String reciterName, [String? reciterNameArabic]) {
    state = state.copyWith(
      reciterId: reciterId,
      reciterName: reciterName,
      reciterNameArabic: reciterNameArabic ?? reciterName,
    );
  }

  Future<void> switchReciter(String reciterId, String reciterName, [String? reciterNameArabic]) async {
    if (state.reciterId == reciterId) return;
    final wasPlaying = state.isPlaying;
    final currentSurah = state.currentSurahNumber;
    final currentAyah = state.currentAyahNumber;

    await stop();
    setReciter(reciterId, reciterName, reciterNameArabic);

    if (wasPlaying && currentSurah != null && currentAyah != null) {
      await playAyah(currentSurah, currentAyah);
    }
  }

  void _handlePlaybackError(Object error) {
    final errStr = error.toString().toLowerCase();
    QuranAudioErrorType errorType;
    String arabicMsg;

    if (errStr.contains('licens') || errStr.contains('audiolicensingexception')) {
      errorType = QuranAudioErrorType.licensingBlocked;
      if (errStr.contains('full-surah continuous files') ||
          errStr.contains('does not support individual verse')) {
        arabicMsg = 'تسجيل هذا القارئ متوفر كسورة كاملة متصلة وليس مقاطع مجزأة لكل آية. يمكنك الاستماع إلى السورة كاملة.';
      } else if (errStr.contains('anas adam') || errStr.contains('anas_adam') || errStr.contains('anasskoko')) {
        arabicMsg = 'هذه السورة غير متوفرة ضمن تلاوات القارئ أنس آدم (متاح 27 سورة موثقة برخصة CC BY-SA 4.0).';
      } else {
        arabicMsg = 'خدمة التلاوة الصوتية لهذه السورة غير متاحة حالياً.';
      }
    } else if (error is TimeoutException || errStr.contains('timeout')) {
      errorType = QuranAudioErrorType.timeout;
      arabicMsg = 'استغرق تحميل التلاوة وقتاً أطول من المعتاد. يرجى التحقق من الشبكة أو تنزيل السورة للاستماع بدون إنترنت.';
    } else if (errStr.contains('socketexception') ||
        errStr.contains('network') ||
        errStr.contains('connection') ||
        errStr.contains('failed host lookup') ||
        errStr.contains('permission denied')) {
      errorType = QuranAudioErrorType.noInternet;
      arabicMsg = 'لا يوجد اتصال بالإنترنت، ولم يتم تنزيل هذا المقطع مسبقاً. يمكنك تنزيل تلاوة السورة للاستماع بدون إنترنت.';
    } else if (errStr.contains('404') || errStr.contains('not found')) {
      errorType = QuranAudioErrorType.notFound;
      arabicMsg = 'الملف الصوتي غير متوفر لهذه الآية في خادم التلاوات.';
    } else if (errStr.contains('500') || errStr.contains('502') || errStr.contains('503')) {
      errorType = QuranAudioErrorType.serverError;
      arabicMsg = 'خادم التلاوات غير متاح حالياً. يرجى المحاولة بعد قليل.';
    } else {
      errorType = QuranAudioErrorType.playbackFailed;
      arabicMsg = 'تعذر تشغيل التلاوة. يرجى المحاولة مجدداً.';
    }

    state = state.copyWith(
      status: QuranPlaybackStatus.error,
      isLoading: false,
      isPlaying: false,
      errorMessage: arabicMsg,
      errorType: errorType,
    );
  }

  @override
  void dispose() {
    _repeatTimer?.cancel();
    _sessionId++;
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
