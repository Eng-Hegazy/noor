import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/content_providers/audio_provider.dart';
import 'audio_download_queue_manager.dart';
import 'audio_playback_service.dart';
import 'default_audio_provider.dart';
import 'just_audio_playback_service.dart';
import 'quran_foundation_audio_provider.dart';

final audioProvider = Provider<AudioProvider>((ref) {
  return DefaultAudioProvider(
    clearedReciters: DefaultAudioProvider.allClearedReciters,
  );
});

final quranFoundationAudioProvider = Provider<QuranFoundationAudioProvider>((ref) {
  return QuranFoundationAudioProvider();
});

final audioPlaybackServiceProvider = Provider<AudioPlaybackService>((ref) {
  final service = JustAudioPlaybackService();
  ref.onDispose(() => service.dispose());
  return service;
});

final audioDownloadQueueManagerProvider =
    ChangeNotifierProvider<AudioDownloadQueueManager>((ref) {
  final provider = ref.watch(audioProvider);
  return AudioDownloadQueueManager(provider);
});
