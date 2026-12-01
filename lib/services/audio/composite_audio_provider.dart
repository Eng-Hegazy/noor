import '../../data/content_providers/audio_provider.dart';

/// An [AudioProvider] that delegates to multiple sub-providers.
/// Enables seamless coexistence of Quran.Foundation streaming reciters
/// and verified standalone offline reciters (e.g. Anas Adam).
class CompositeAudioProvider implements AudioProvider {
  CompositeAudioProvider({
    required this.providers,
  });

  final List<AudioProvider> providers;

  @override
  Future<List<Reciter>> getAvailableReciters() async {
    final all = <Reciter>[];
    for (final p in providers) {
      final reciters = await p.getAvailableReciters();
      all.addAll(reciters);
    }
    return all;
  }

  Future<AudioProvider> _providerFor(String reciterId) async {
    for (final p in providers) {
      final reciters = await p.getAvailableReciters();
      if (reciters.any((r) => r.id == reciterId)) {
        return p;
      }
    }
    return providers.first;
  }

  @override
  Future<String> getAyahAudioUrl({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final p = await _providerFor(reciterId);
    return p.getAyahAudioUrl(
      reciterId: reciterId,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
  }

  @override
  Future<String> getAudioUrl({
    required String reciterId,
    required int surahNumber,
  }) async {
    final p = await _providerFor(reciterId);
    return p.getAudioUrl(
      reciterId: reciterId,
      surahNumber: surahNumber,
    );
  }

  @override
  Future<String> downloadAyahAudio({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
    void Function(double progress)? onProgress,
  }) async {
    final p = await _providerFor(reciterId);
    return p.downloadAyahAudio(
      reciterId: reciterId,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      onProgress: onProgress,
    );
  }

  @override
  Future<String> downloadSurahAudio({
    required String reciterId,
    required int surahNumber,
    void Function(double progress)? onProgress,
  }) async {
    final p = await _providerFor(reciterId);
    return p.downloadSurahAudio(
      reciterId: reciterId,
      surahNumber: surahNumber,
      onProgress: onProgress,
    );
  }

  @override
  Future<bool> isAyahDownloaded({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final p = await _providerFor(reciterId);
    return p.isAyahDownloaded(
      reciterId: reciterId,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
  }

  @override
  Future<bool> isDownloaded({
    required String reciterId,
    required int surahNumber,
  }) async {
    final p = await _providerFor(reciterId);
    return p.isDownloaded(
      reciterId: reciterId,
      surahNumber: surahNumber,
    );
  }

  @override
  Future<void> deleteDownloadedAyah({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final p = await _providerFor(reciterId);
    return p.deleteDownloadedAyah(
      reciterId: reciterId,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
  }

  @override
  Future<void> deleteDownloadedAudio({
    required String reciterId,
    required int surahNumber,
  }) async {
    final p = await _providerFor(reciterId);
    return p.deleteDownloadedAudio(
      reciterId: reciterId,
      surahNumber: surahNumber,
    );
  }

  @override
  Future<int> getDownloadedBytes({required String reciterId}) async {
    final p = await _providerFor(reciterId);
    return p.getDownloadedBytes(reciterId: reciterId);
  }

  @override
  Future<void> deleteReciterAudio({required String reciterId}) async {
    final p = await _providerFor(reciterId);
    return p.deleteReciterAudio(reciterId: reciterId);
  }
}
