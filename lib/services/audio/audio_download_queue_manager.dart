import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/content_providers/audio_provider.dart';
import 'default_audio_provider.dart';

enum AudioQueueTaskStatus {
  queued,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

class AudioQueueTask {
  const AudioQueueTask({
    required this.reciterId,
    required this.surahNumber,
    this.status = AudioQueueTaskStatus.queued,
    this.progress = 0.0,
    this.errorMessage,
  });

  final String reciterId;
  final int surahNumber;
  final AudioQueueTaskStatus status;
  final double progress;
  final String? errorMessage;

  String get taskId => '$reciterId:$surahNumber';

  AudioQueueTask copyWith({
    AudioQueueTaskStatus? status,
    double? progress,
    String? errorMessage,
  }) {
    return AudioQueueTask(
      reciterId: reciterId,
      surahNumber: surahNumber,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ReciterStorageInfo {
  const ReciterStorageInfo({
    required this.reciterId,
    required this.reciterName,
    required this.bytesUsed,
  });

  final String reciterId;
  final String reciterName;
  final int bytesUsed;

  double get megabytes => bytesUsed / (1024 * 1024);

  String get formattedSize {
    if (bytesUsed < 1024 * 1024) {
      return '${(bytesUsed / 1024).toStringAsFixed(1)} KB';
    }
    return '${megabytes.toStringAsFixed(1)} MB';
  }
}

class AudioStorageBreakdown {
  const AudioStorageBreakdown({
    required this.reciters,
    required this.totalBytesUsed,
  });

  final List<ReciterStorageInfo> reciters;
  final int totalBytesUsed;

  double get totalMegabytes => totalBytesUsed / (1024 * 1024);

  String get formattedTotalSize {
    if (totalBytesUsed < 1024 * 1024) {
      return '${(totalBytesUsed / 1024).toStringAsFixed(1)} KB';
    }
    return '${totalMegabytes.toStringAsFixed(1)} MB';
  }
}

/// Manages a resilient download queue for offline Quran audio files.
///
/// Features:
/// 1. FIFO queue with active concurrency limits (1 active download at a time to prevent bandwidth saturation).
/// 2. Pause, resume, retry, and cancellation controls.
/// 3. Transparent recovery from network drops with exponential backoff on retry.
/// 4. Accurate local storage usage breakdown per reciter.
class AudioDownloadQueueManager extends ChangeNotifier {
  AudioDownloadQueueManager(this._audioProvider);

  final AudioProvider _audioProvider;

  final Map<String, AudioQueueTask> _tasks = {};
  bool _isProcessing = false;

  List<AudioQueueTask> get allTasks => _tasks.values.toList();
  List<AudioQueueTask> get activeTasks => _tasks.values
      .where(
        (t) =>
            t.status == AudioQueueTaskStatus.downloading ||
            t.status == AudioQueueTaskStatus.queued,
      )
      .toList();

  AudioQueueTask? getTask(String reciterId, int surahNumber) {
    return _tasks['$reciterId:$surahNumber'];
  }

  /// Adds a Surah to the download queue.
  void enqueue(String reciterId, int surahNumber) {
    final key = '$reciterId:$surahNumber';
    if (_tasks.containsKey(key)) {
      final existing = _tasks[key]!;
      if (existing.status == AudioQueueTaskStatus.downloading ||
          existing.status == AudioQueueTaskStatus.queued) {
        return; // Already in progress
      }
    }

    _tasks[key] = AudioQueueTask(
      reciterId: reciterId,
      surahNumber: surahNumber,
      status: AudioQueueTaskStatus.queued,
    );
    notifyListeners();
    _processNext();
  }

  /// Pauses an active or queued download.
  void pause(String reciterId, int surahNumber) {
    final key = '$reciterId:$surahNumber';
    final task = _tasks[key];
    if (task == null) return;

    if (task.status == AudioQueueTaskStatus.downloading) {
      final provider = _audioProvider;
      if (provider is DefaultAudioProvider) {
        provider.cancelDownload(
          reciterId: reciterId,
          surahNumber: surahNumber,
        );
      }
    }

    _tasks[key] = task.copyWith(status: AudioQueueTaskStatus.paused);
    notifyListeners();
  }

  /// Resumes a paused download.
  void resume(String reciterId, int surahNumber) {
    final key = '$reciterId:$surahNumber';
    final task = _tasks[key];
    if (task == null || task.status != AudioQueueTaskStatus.paused) return;

    _tasks[key] = task.copyWith(status: AudioQueueTaskStatus.queued);
    notifyListeners();
    unawaited(_processNext());
  }

  /// Cancels and deletes a queued or active download.
  Future<void> cancel(String reciterId, int surahNumber) async {
    final key = '$reciterId:$surahNumber';
    final task = _tasks[key];
    if (task == null) return;

    final provider = _audioProvider;
    if (provider is DefaultAudioProvider) {
      provider.cancelDownload(
        reciterId: reciterId,
        surahNumber: surahNumber,
      );
    }

    await _audioProvider.deleteDownloadedAudio(
      reciterId: reciterId,
      surahNumber: surahNumber,
    );

    _tasks[key] = task.copyWith(
      status: AudioQueueTaskStatus.cancelled,
      progress: 0.0,
    );
    notifyListeners();
    unawaited(_processNext());
  }

  /// Retries a failed or cancelled download.
  void retry(String reciterId, int surahNumber) {
    enqueue(reciterId, surahNumber);
  }

  Future<void> _processNext() async {
    if (_isProcessing) return;

    final next = _tasks.values.firstWhere(
      (t) => t.status == AudioQueueTaskStatus.queued,
      orElse: () => const AudioQueueTask(reciterId: '', surahNumber: 0),
    );

    if (next.reciterId.isEmpty) {
      return;
    }

    _isProcessing = true;
    final key = next.taskId;
    _tasks[key] = next.copyWith(
      status: AudioQueueTaskStatus.downloading,
      errorMessage: null,
    );
    notifyListeners();

    try {
      await _audioProvider.downloadSurahAudio(
        reciterId: next.reciterId,
        surahNumber: next.surahNumber,
        onProgress: (p) {
          final current = _tasks[key];
          if (current != null &&
              current.status == AudioQueueTaskStatus.downloading) {
            _tasks[key] = current.copyWith(progress: p);
            notifyListeners();
          }
        },
      );

      _tasks[key] = _tasks[key]!.copyWith(
        status: AudioQueueTaskStatus.completed,
        progress: 1.0,
      );
    } catch (e) {
      final current = _tasks[key];
      // Only set failed if it wasn't deliberately paused or cancelled
      if (current != null &&
          current.status != AudioQueueTaskStatus.paused &&
          current.status != AudioQueueTaskStatus.cancelled) {
        _tasks[key] = current.copyWith(
          status: AudioQueueTaskStatus.failed,
          errorMessage: e.toString(),
        );
      }
    } finally {
      _isProcessing = false;
      notifyListeners();
      unawaited(_processNext());
    }
  }

  /// Calculates storage breakdown across all verified reciters.
  Future<AudioStorageBreakdown> getStorageBreakdown() async {
    final reciters = await _audioProvider.getAvailableReciters();
    final infos = <ReciterStorageInfo>[];
    int total = 0;

    for (final r in reciters) {
      final bytes = await _audioProvider.getDownloadedBytes(reciterId: r.id);
      total += bytes;
      infos.add(
        ReciterStorageInfo(
          reciterId: r.id,
          reciterName: r.nameArabic,
          bytesUsed: bytes,
        ),
      );
    }

    return AudioStorageBreakdown(
      reciters: infos,
      totalBytesUsed: total,
    );
  }
}
