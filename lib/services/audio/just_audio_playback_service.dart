import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'audio_playback_service.dart';

/// Concrete [AudioPlaybackService] backed by [AudioPlayer] from `just_audio`.
///
/// Supports offline local playback and online streaming of verified recitation audio.
class JustAudioPlaybackService implements AudioPlaybackService {
  JustAudioPlaybackService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  Timer? _sleepTimer;

  AudioPlayer get player => _player;

  @override
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Duration get currentPosition => _player.position;

  @override
  Duration? get totalDuration => _player.duration;

  @override
  bool get isPlaying => _player.playing;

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
  Future<void> playUrl(String url) async {
    try {
      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      debugPrint('JustAudioPlaybackService.playUrl error: $e');
      rethrow;
    }
  }

  @override
  Future<void> resume() async {
    try {
      await _player.play();
    } catch (e) {
      debugPrint('JustAudioPlaybackService.resume error: $e');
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
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
  }

  @override
  Future<void> setLoopMode(LoopMode mode) async {
    await _player.setLoopMode(mode);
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
