import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/content_providers/audio_provider.dart';
import 'audio_playback_service.dart';
import 'default_audio_provider.dart';
import 'just_audio_playback_service.dart';

final audioProvider = Provider<AudioProvider>((ref) {
  return DefaultAudioProvider();
});

final audioPlaybackServiceProvider = Provider<AudioPlaybackService>((ref) {
  final service = JustAudioPlaybackService();
  ref.onDispose(() => service.dispose());
  return service;
});
