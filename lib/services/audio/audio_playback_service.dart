import 'package:just_audio/just_audio.dart';

/// Wraps just_audio + audio_service for Qur'an recitation playback
/// (background playback, lock-screen controls, queue, sleep timer, seeking).
abstract interface class AudioPlaybackService {
  Future<void> play(String localFilePath);
  Future<void> playUrl(String url);
  Future<void> resume();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> setLoopMode(LoopMode mode);
  Future<void> setSleepTimer(Duration duration);
  Stream<PlayerState> get playerStateStream;
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Duration get currentPosition;
  Duration? get totalDuration;
  bool get isPlaying;
}
