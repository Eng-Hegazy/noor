import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noor/data/content_providers/audio_provider.dart';
import 'package:noor/features/quran/application/quran_audio_controller.dart';
import 'package:noor/services/audio/audio_playback_service.dart';
import 'package:noor/services/audio/audio_providers.dart';

class FakeAudioPlaybackService implements AudioPlaybackService {
  String? lastPlayedPath;
  String? lastPlayedUrl;
  double currentSpeed = 1.0;
  bool isPlayingState = false;
  Duration currentPositionState = Duration.zero;
  Duration? totalDurationState = const Duration(seconds: 15);

  final StreamController<PlayerState> playerStateController =
      StreamController<PlayerState>.broadcast();
  final StreamController<Duration> positionController =
      StreamController<Duration>.broadcast();
  final StreamController<Duration?> durationController =
      StreamController<Duration?>.broadcast();

  @override
  Future<void> play(String localFilePath) async {
    lastPlayedPath = localFilePath;
    isPlayingState = true;
    playerStateController.add(PlayerState(true, ProcessingState.ready));
  }

  @override
  Future<void> playUrl(String url) async {
    lastPlayedUrl = url;
    isPlayingState = true;
    playerStateController.add(PlayerState(true, ProcessingState.ready));
  }

  @override
  Future<void> resume() async {
    isPlayingState = true;
    playerStateController.add(PlayerState(true, ProcessingState.ready));
  }

  @override
  Future<void> pause() async {
    isPlayingState = false;
    playerStateController.add(PlayerState(false, ProcessingState.ready));
  }

  @override
  Future<void> stop() async {
    isPlayingState = false;
    playerStateController.add(PlayerState(false, ProcessingState.idle));
  }

  @override
  Future<void> seek(Duration position) async {
    currentPositionState = position;
    positionController.add(position);
  }

  @override
  Future<void> setSpeed(double speed) async {
    currentSpeed = speed;
  }

  @override
  Future<void> setLoopMode(LoopMode mode) async {}

  @override
  Future<void> setSleepTimer(Duration duration) async {}

  @override
  Duration get currentPosition => currentPositionState;

  @override
  Stream<Duration?> get durationStream => durationController.stream;

  @override
  bool get isPlaying => isPlayingState;

  @override
  Stream<PlayerState> get playerStateStream => playerStateController.stream;

  @override
  Stream<Duration> get positionStream => positionController.stream;

  @override
  Duration? get totalDuration => totalDurationState;

  void dispose() {
    playerStateController.close();
    positionController.close();
    durationController.close();
  }
}

class FakeAudioProvider implements AudioProvider {
  final Set<String> downloadedAyahs = {};

  @override
  Future<List<Reciter>> getAvailableReciters() async {
    return const [
      Reciter(
        id: 'aaqib_azeez_cc0',
        name: 'Aaqib Azeez (Murattal - CC0 & CC BY-SA 4.0)',
        nameArabic: 'عاقب عزيز (مرتل - رخص مشاع إبداعي معتمدة)',
        sourceName: 'Wikimedia Commons',
        sourceAttributionUrl: 'https://commons.wikimedia.org',
        isPartialCollection: true,
        availableSurahs: [1, 67, 78, 103, 108, 112, 113, 114],
      ),
      Reciter(
        id: 'husary',
        name: 'Mahmoud Khalil Al-Husary',
        nameArabic: 'محمود خليل الحصري (مرتل)',
        sourceName: 'Egyptian Radio',
        sourceAttributionUrl: 'https://everyayah.com',
      ),
    ];
  }

  @override
  Future<String> getAyahAudioUrl({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final key = '$reciterId:${surahNumber}_$ayahNumber';
    if (downloadedAyahs.contains(key)) {
      return '/local/storage/$reciterId/${surahNumber}_$ayahNumber.mp3';
    }
    return 'https://everyayah.com/data/Husary_128kbps/${surahNumber.toString().padLeft(3, '0')}${ayahNumber.toString().padLeft(3, '0')}.mp3';
  }

  @override
  Future<bool> isAyahDownloaded({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    return downloadedAyahs.contains('$reciterId:${surahNumber}_$ayahNumber');
  }

  @override
  Future<String> downloadAyahAudio({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
    void Function(double progress)? onProgress,
  }) async {
    downloadedAyahs.add('$reciterId:${surahNumber}_$ayahNumber');
    onProgress?.call(1.0);
    return '/local/storage/$reciterId/${surahNumber}_$ayahNumber.mp3';
  }

  @override
  Future<void> deleteDownloadedAyah({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    downloadedAyahs.remove('$reciterId:${surahNumber}_$ayahNumber');
  }

  @override
  Future<void> deleteDownloadedAudio({required String reciterId, required int surahNumber}) async {}

  @override
  Future<void> deleteReciterAudio({required String reciterId}) async {
    downloadedAyahs.clear();
  }

  @override
  Future<String> downloadSurahAudio({
    required String reciterId,
    required int surahNumber,
    void Function(double progress)? onProgress,
  }) async {
    return '/local/storage/$reciterId/$surahNumber.mp3';
  }

  @override
  Future<String> getAudioUrl({required String reciterId, required int surahNumber}) async {
    return 'https://server13.mp3quran.net/husr/$surahNumber.mp3';
  }

  @override
  Future<int> getDownloadedBytes({required String reciterId}) async => 1024;

  @override
  Future<bool> isDownloaded({required String reciterId, required int surahNumber}) async => false;
}

void main() {
  late ProviderContainer container;
  late FakeAudioPlaybackService fakePlaybackService;
  late FakeAudioProvider fakeAudioProv;

  setUp(() {
    fakePlaybackService = FakeAudioPlaybackService();
    fakeAudioProv = FakeAudioProvider();

    container = ProviderContainer(
      overrides: [
        audioPlaybackServiceProvider.overrideWithValue(fakePlaybackService),
        audioProvider.overrideWithValue(fakeAudioProv),
      ],
    );
  });

  tearDown(() {
    container.dispose();
    fakePlaybackService.dispose();
  });

  test('playAyah streams online URL when not downloaded', () async {
    final controller = container.read(quranAudioControllerProvider.notifier);

    await controller.playAyah(1, 1, maxAyahsInSurah: 7);
    final state = container.read(quranAudioControllerProvider);

    expect(state.currentSurahNumber, equals(1));
    expect(state.currentAyahNumber, equals(1));
    expect(state.isOffline, isFalse);
    expect(fakePlaybackService.lastPlayedUrl, contains('001001.mp3'));
    expect(fakePlaybackService.lastPlayedPath, isNull);
  });

  test('playAyah plays local file when downloaded', () async {
    final selectedReciter = container.read(quranAudioControllerProvider).reciterId;
    fakeAudioProv.downloadedAyahs.add('$selectedReciter:1_2');
    final controller = container.read(quranAudioControllerProvider.notifier);

    await controller.playAyah(1, 2, maxAyahsInSurah: 7);
    final state = container.read(quranAudioControllerProvider);

    expect(state.currentSurahNumber, equals(1));
    expect(state.currentAyahNumber, equals(2));
    expect(state.isOffline, isTrue);
    expect(fakePlaybackService.lastPlayedPath, equals('/local/storage/$selectedReciter/1_2.mp3'));
  });

  test('nextAyah and previousAyah navigate through surah verses accurately', () async {
    final controller = container.read(quranAudioControllerProvider.notifier);

    await controller.playAyah(1, 1, maxAyahsInSurah: 7);
    expect(container.read(quranAudioControllerProvider).currentAyahNumber, equals(1));

    await controller.nextAyah();
    expect(container.read(quranAudioControllerProvider).currentAyahNumber, equals(2));

    await controller.previousAyah();
    expect(container.read(quranAudioControllerProvider).currentAyahNumber, equals(1));

    // Boundary check: cannot go below 1
    await controller.previousAyah();
    expect(container.read(quranAudioControllerProvider).currentAyahNumber, equals(1));
  });

  test('speed and repeat settings update controller state and service', () async {
    final controller = container.read(quranAudioControllerProvider.notifier);

    await controller.setSpeed(0.75);
    expect(container.read(quranAudioControllerProvider).speed, equals(0.75));
    expect(fakePlaybackService.currentSpeed, equals(0.75));

    controller.setRepeatCount(3);
    expect(container.read(quranAudioControllerProvider).repeatCount, equals(3));
    expect(container.read(quranAudioControllerProvider).repeatTimesLeft, equals(3));
  });

  test('reciter selection updates state correctly', () {
    final controller = container.read(quranAudioControllerProvider.notifier);

    controller.setReciter('alafasy', 'Mishary Rashid Alafasy', 'مشاري راشد العفاسي');
    final state = container.read(quranAudioControllerProvider);

    expect(state.reciterId, equals('alafasy'));
    expect(state.reciterName, equals('Mishary Rashid Alafasy'));
    expect(state.reciterNameArabic, equals('مشاري راشد العفاسي'));
  });

  test('playFullSurah sets isFullSurahPlayback true and plays full surah url', () async {
    final controller = container.read(quranAudioControllerProvider.notifier);

    await controller.playFullSurah(1);
    final state = container.read(quranAudioControllerProvider);

    expect(state.isFullSurahPlayback, isTrue);
    expect(state.currentSurahNumber, equals(1));
    expect(state.currentAyahNumber, equals(1));
    expect(fakePlaybackService.lastPlayedUrl, contains('/1.mp3'));
  });

  test('repetition with delay sets isWaitingRepeatDelay and handles completion', () async {
    final controller = container.read(quranAudioControllerProvider.notifier);

    controller.setRepeatCount(3);
    controller.setRepeatDelaySeconds(1);
    await controller.playAyah(1, 1, maxAyahsInSurah: 7);

    expect(container.read(quranAudioControllerProvider).repeatCount, equals(3));
    expect(container.read(quranAudioControllerProvider).repeatDelaySeconds, equals(1));
    expect(container.read(quranAudioControllerProvider).isFullSurahPlayback, isFalse);

    // Simulate completion of ayah
    fakePlaybackService.playerStateController.add(
      PlayerState(false, ProcessingState.completed),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    // While waiting repeat delay, isWaitingRepeatDelay is true and repeatTimesLeft decrements
    final waitingState = container.read(quranAudioControllerProvider);
    expect(waitingState.isWaitingRepeatDelay, isTrue);
    expect(waitingState.repeatTimesLeft, equals(2));

    // Changing ayah immediately cancels the delay timer
    await controller.playAyah(1, 2, maxAyahsInSurah: 7);
    final newState = container.read(quranAudioControllerProvider);
    expect(newState.isWaitingRepeatDelay, isFalse);
    expect(newState.currentAyahNumber, equals(2));
  });

  test('stop cancels repeat delay immediately', () async {
    final controller = container.read(quranAudioControllerProvider.notifier);

    controller.setRepeatCount(2);
    controller.setRepeatDelaySeconds(2);
    await controller.playAyah(1, 1, maxAyahsInSurah: 7);

    // Simulate completion
    fakePlaybackService.playerStateController.add(
      PlayerState(false, ProcessingState.completed),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(quranAudioControllerProvider).isWaitingRepeatDelay, isTrue);

    await controller.stop();
    final stoppedState = container.read(quranAudioControllerProvider);
    expect(stoppedState.isWaitingRepeatDelay, isFalse);
    expect(stoppedState.isPlaying, isFalse);
  });
}
