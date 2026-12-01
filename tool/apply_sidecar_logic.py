import re

with open('lib/services/audio/default_audio_provider.dart', 'r', encoding='utf-8') as f:
    content = f.read()

sidecar_method = """
  Future<void> _saveAttributionSidecar({
    required String reciterId,
    required int surahNumber,
    required File audioFile,
  }) async {
    try {
      final reciter = _clearedReciters.firstWhere(
        (r) => r.id == reciterId,
        orElse: () => anasAdamReciter,
      );
      final sidecarFile = File('${p.withoutExtension(audioFile.path)}.attribution.json');
      final sourceUrl = reciter.getSurahSourceUrl(surahNumber);
      final license = reciter.getSurahLicense(surahNumber);
      final licenseUrl = reciter.getSurahLicenseUrl(surahNumber);
      final remoteUrl = _getRemoteAudioUrl(reciterId, surahNumber);

      final metadata = {
        'reciter_id': reciter.id,
        'reciter_name': reciter.name,
        'reciter_name_arabic': reciter.nameArabic,
        'author': AnasAdamCatalog.author,
        'surah_number': surahNumber,
        'audio_filename': p.basename(audioFile.path),
        'remote_audio_url': remoteUrl,
        'source_file_page': sourceUrl,
        'license': license,
        'license_deed_url': licenseUrl,
        'riwayah': "Hafs 'an 'Asim",
        'attribution_notice':
            'Recited by Anasskoko (Anas Adam). Licensed under CC BY-SA 4.0. Own work hosted on Wikimedia Commons.',
        'downloaded_at': DateTime.now().toIso8601String(),
      };

      await sidecarFile.writeAsString(jsonEncode(metadata));
    } catch (_) {}
  }
"""

if '_saveAttributionSidecar' not in content:
    target = '  @override\n  Future<void> deleteDownloadedAudio({'
    if target in content:
        content = content.replace(target, sidecar_method + '\n' + target)
    else:
        target_crlf = '  @override\r\n  Future<void> deleteDownloadedAudio({'
        content = content.replace(target_crlf, sidecar_method.replace('\n', '\r\n') + '\r\n' + target_crlf)

old_exec = """    return _executeDownloadWithResume(
      url: url,
      partFile: partFile,
      finalFile: localFile,
      cancelToken: cancelToken,
      tokenKey: tokenKey,
      onProgress: onProgress,
    );"""

new_exec = """    final resultPath = await _executeDownloadWithResume(
      url: url,
      partFile: partFile,
      finalFile: localFile,
      cancelToken: cancelToken,
      tokenKey: tokenKey,
      onProgress: onProgress,
    );

    await _saveAttributionSidecar(
      reciterId: reciterId,
      surahNumber: surahNumber,
      audioFile: localFile,
    );

    return resultPath;"""

if new_exec not in content and new_exec.replace('\n', '\r\n') not in content:
    if old_exec in content:
        content = content.replace(old_exec, new_exec)
    else:
        content = content.replace(old_exec.replace('\n', '\r\n'), new_exec.replace('\n', '\r\n'))

old_delete = """    if (file.existsSync()) {
      await file.delete();
    }"""

new_delete = """    if (file.existsSync()) {
      await file.delete();
    }
    final sidecarFile = File('${p.withoutExtension(file.path)}.attribution.json');
    if (sidecarFile.existsSync()) {
      await sidecarFile.delete();
    }"""

if new_delete not in content and new_delete.replace('\n', '\r\n') not in content:
    if old_delete in content:
        content = content.replace(old_delete, new_delete)
    else:
        content = content.replace(old_delete.replace('\n', '\r\n'), new_delete.replace('\n', '\r\n'))

with open('lib/services/audio/default_audio_provider.dart', 'w', encoding='utf-8') as f:
    f.write(content)

print("default_audio_provider.dart sidecar logic installed successfully.")
