/// Wraps just_audio + audio_service for Qur'an recitation playback
/// (background playback, lock-screen controls, queue, sleep timer).
/// Scaffolding only in this milestone — real implementation lands with
/// the Qur'an reader feature, once an AudioProvider implementation
/// (on-demand download from a verified source, per the content audit)
/// exists to feed it.
abstract interface class AudioPlaybackService {
  Future<void> play(String localFilePath);
  Future<void> pause();
  Future<void> stop();
  Future<void> setSleepTimer(Duration duration);
}
