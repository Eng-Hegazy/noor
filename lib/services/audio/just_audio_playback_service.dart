import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'audio_playback_service.dart';

/// Concrete [AudioPlaybackService] backed by [AudioPlayer] from `just_audio`.
///
/// Designed for offline local playback of downloaded surah audio files.
class JustAudioPlaybackService implements AudioPlaybackService {
  JustAudioPlaybackService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  Timer? _sleepTimer;

  AudioPlayer get player => _player;

  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Future<void> play(String localFilePath) async {
    try {
      await _player.setFilePath(localFilePath);
      await _player.play();
    } catch (e) {
      debugPrint('JustAudioPlaybackService.play error: $e');
      rethrow;
    }
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    await _player.stop();
  }

  @override
  Future<void> setSleepTimer(Duration duration) async {
    _sleepTimer?.cancel();
    _sleepTimer = Timer(duration, () async {
      await stop();
    });
  }

  Future<void> dispose() async {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    await _player.dispose();
  }
}
