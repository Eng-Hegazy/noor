import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../../core/providers/database_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../data/content_providers/audio_provider.dart';
import '../../../../data/database/drift/noor_database.dart' as db;
import '../../../../services/audio/audio_providers.dart';
import '../../../../services/audio/default_audio_provider.dart';
import '../../application/quran_audio_controller.dart';

class RecitersDownloadsScreen extends ConsumerStatefulWidget {
  const RecitersDownloadsScreen({super.key});

  @override
  ConsumerState<RecitersDownloadsScreen> createState() => _RecitersDownloadsScreenState();
}

class _RecitersDownloadsScreenState extends ConsumerState<RecitersDownloadsScreen> {
  List<Reciter> _reciters = [];
  Map<String, int> _reciterStorageBytes = {};
  List<db.Surah> _surahs = [];
  Map<int, bool> _downloadedSurahs = {};
  int? _downloadingSurahNumber;
  double _downloadProgress = 0.0;
  String? _downloadStatusText;
  bool _isLoading = true;
  bool _isLicensingGated = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final audioProv = ref.read(audioProvider);
      final repo = ref.read(quranRepositoryProvider);
      final audioState = ref.read(quranAudioControllerProvider);

      final reciters = await audioProv.getAvailableReciters();
      final isGated = reciters.isEmpty;
      final surahs = await repo.getAllSurahs();

      final storageMap = <String, int>{};
      await Future.wait(
        reciters.map((r) async {
          final bytes = await audioProv.getDownloadedBytes(reciterId: r.id);
          storageMap[r.id] = bytes;
        }),
      );

      final downloadedMap = <int, bool>{};
      await Future.wait(
        surahs.map((s) async {
          final isDown = await audioProv.isDownloaded(
                reciterId: audioState.reciterId,
                surahNumber: s.number,
              ) ||
              await audioProv.isAyahDownloaded(
                reciterId: audioState.reciterId,
                surahNumber: s.number,
                ayahNumber: 1,
              );
          downloadedMap[s.number] = isDown;
        }),
      );

      if (mounted) {
        setState(() {
          _reciters = reciters;
          _isLicensingGated = isGated;
          _surahs = surahs;
          _reciterStorageBytes = storageMap;
          _downloadedSurahs = downloadedMap;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showReciterLicensingDialog(Reciter reciter) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.lock_clock_outlined, size: 36, color: AppColors.gold),
        title: Text(
          isArabic ? 'تنبيه حول القارئ' : 'Reciter Information',
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic && reciter.nameArabic.isNotEmpty ? reciter.nameArabic : reciter.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              reciter.sourceName,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Text(
              isArabic
                  ? 'تسجيلات هذا القارئ غير مفعلة للتنزيل حالياً، يمكنك اختيار أحد القراء المعتمدين في القائمة الرئيسية.'
                  : 'Recordings for this reciter cannot be streamed or downloaded pending documented redistribution agreements. NOOR does not serve unverified audio.',
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push('/provenance');
            },
            child: Text(isArabic ? 'سجل المصادر' : 'View Provenance'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'حسناً' : 'Understood'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDownloadUnavailableDialog(db.Surah surah) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.policy_outlined, size: 36, color: AppColors.gold),
        title: Text(
          isArabic ? 'تنزيل السور غير متاح حالياً' : 'Download Currently Unavailable',
          textAlign: TextAlign.center,
        ),
        content: Text(
          isArabic
              ? 'تنزيل سورة ${surah.nameArabic} غير متوفر دون اتصال حالياً، ولكن يمكنك الاستماع إليها مباشرة عبر البث المباشر أثناء القراءة.'
              : 'Downloading Surah ${surah.nameTransliteration} is temporarily withheld pending written redistribution agreements, adhering to NOOR\'s ethical provenance policy.',
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push('/provenance');
            },
            child: Text(isArabic ? 'سجل التراخيص' : 'View Provenance'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'حسناً' : 'Understood'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSurahNotInCollectionDialog(db.Surah surah, Reciter reciter) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.info_outline, size: 36, color: AppColors.tealPrimary),
        title: Text(
          isArabic ? 'السورة غير متوفرة في المجموعة' : 'Surah Not in Collection',
          textAlign: TextAlign.center,
        ),
        content: Text(
          isArabic
              ? 'سورة ${surah.nameArabic} غير متوفرة ضمن التسجيلات الموثقة للقارئ (${reciter.nameArabic.isNotEmpty ? reciter.nameArabic : reciter.name}). يقتصر هذا الأرشيف على ${reciter.availableSurahs?.length ?? 0} سورة موثقة برخصة CC BY-SA 4.0. لا تتوفر تلاوات لباقي السور حالياً التزاماً بسياسة حماية الحقوق الفكرية.'
              : 'Surah ${surah.nameTransliteration} is not included in the verified partial collection of ${reciter.name} (${reciter.availableSurahs?.length ?? 0} Surahs available under CC BY-SA 4.0). Remaining surahs are currently unavailable to uphold intellectual property integrity.',
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'حسناً' : 'OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showStreamingOnlyDialog(Reciter reciter) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final reciterTitle = reciter.nameArabic.isNotEmpty ? reciter.nameArabic : reciter.name;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.wifi, size: 36, color: Colors.blue),
        title: Text(
          isArabic ? 'بث مباشر آية بآية (Quran Foundation)' : 'Online Streaming (Quran Foundation)',
          textAlign: TextAlign.center,
        ),
        content: Text(
          isArabic
              ? 'تلاوات القارئ ($reciterTitle) متوفرة للبث المباشر عبر الإنترنت آية بآية من خلال واجهة Quran Foundation API.\n\nامتثالاً لشروط الاستخدام (Developer Terms) وسياسة التخزين المؤقت المحددة بـ 7 أيام كحد أقصى، لا يدعم التطبيق التنزيل الدائم على الذاكرة المحلية، مما يوفر مساحة جهازك ويضمن الاستماع مباشرة.'
              : 'Recitations by ${reciter.name} are provided via the Quran Foundation Content API for online streaming ayah by ayah.\n\nIn compliance with Quran Foundation Developer Terms (caching limited to 7 days), permanent offline file storage is disabled.',
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'حسناً' : 'OK'),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0.0 MB';
    final mb = bytes / (1024 * 1024);
    if (mb < 1.0) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }

  Future<void> _downloadSurah(db.Surah surah) async {
    if (_downloadingSurahNumber != null) return;
    if (_isLicensingGated) {
      await _showDownloadUnavailableDialog(surah);
      return;
    }
    final audioProv = ref.read(audioProvider);
    final audioState = ref.read(quranAudioControllerProvider);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    setState(() {
      _downloadingSurahNumber = surah.number;
      _downloadProgress = 0.0;
      _downloadStatusText = isArabic
          ? 'جاري تنزيل سورة ${surah.nameArabic}...'
          : 'Downloading Surah ${surah.nameTransliteration}...';
    });

    try {
      final activeReciter = _reciters.firstWhere(
        (r) => r.id == audioState.reciterId,
        orElse: () => DefaultAudioProvider.anasAdamReciter,
      );

      if (activeReciter.isStreamingOnly) {
        setState(() {
          _downloadingSurahNumber = null;
          _downloadStatusText = null;
        });
        await _showStreamingOnlyDialog(activeReciter);
        return;
      }

      if (!activeReciter.supportsAyahPlayback) {
        await audioProv.downloadSurahAudio(
          reciterId: audioState.reciterId,
          surahNumber: surah.number,
          onProgress: (p) {
            if (mounted && _downloadingSurahNumber == surah.number) {
              setState(() {
                _downloadProgress = p;
                _downloadStatusText = isArabic
                    ? 'جاري تنزيل سورة ${surah.nameArabic} (${(p * 100).toStringAsFixed(0)}%)...'
                    : 'Downloading Surah ${surah.nameTransliteration} (${(p * 100).toStringAsFixed(0)}%)...';
              });
            }
          },
        );
      } else {
        final totalAyahs = surah.ayahCount;
        for (int a = 1; a <= totalAyahs; a++) {
          if (!mounted || _downloadingSurahNumber != surah.number) break;

          await audioProv.downloadAyahAudio(
            reciterId: audioState.reciterId,
            surahNumber: surah.number,
            ayahNumber: a,
          );

          if (mounted) {
            setState(() {
              _downloadProgress = a / totalAyahs;
              _downloadStatusText = isArabic
                  ? 'جاري تنزيل الآية $a من $totalAyahs...'
                  : 'Downloading Ayah $a of $totalAyahs...';
            });
          }
        }
      }

      // Refresh storage & downloaded state
      final bytes = await audioProv.getDownloadedBytes(reciterId: audioState.reciterId);
      if (mounted) {
        setState(() {
          _downloadedSurahs[surah.number] = true;
          _reciterStorageBytes[audioState.reciterId] = bytes;
          _downloadingSurahNumber = null;
          _downloadProgress = 0.0;
          _downloadStatusText = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic
                  ? 'تم اكتمال تنزيل سورة ${surah.nameArabic} بنجاح. متاحة الآن بدون إنترنت.'
                  : 'Surah ${surah.nameTransliteration} downloaded. Ready for offline playback.',
            ),
            backgroundColor: AppColors.tealPrimary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloadingSurahNumber = null;
          _downloadProgress = 0.0;
          _downloadStatusText = null;
        });

        if (e is AudioLicensingException) {
          await _showDownloadUnavailableDialog(surah);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic
                    ? 'تعذر استكمال التنزيل. يرجى التحقق من اتصال الإنترنت.'
                    : 'Download failed. Please check internet connection.',
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteSurah(db.Surah surah) async {
    final audioProv = ref.read(audioProvider);
    final audioState = ref.read(quranAudioControllerProvider);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'حذف تلاوة السورة' : 'Delete Surah Audio'),
        content: Text(
          isArabic
              ? 'هل ترغب في حذف الملفات الصوتية لسورة ${surah.nameArabic} لتوفير مساحة التخزين؟'
              : 'Delete downloaded audio files for Surah ${surah.nameTransliteration}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(isArabic ? 'حذف' : 'Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Delete whole-surah audio file (used by whole-surah reciters like Aaqib Azeez)
    await audioProv.deleteDownloadedAudio(
      reciterId: audioState.reciterId,
      surahNumber: surah.number,
    );

    // Delete any individual ayah audio files (used by ayah-level reciters)
    for (int a = 1; a <= surah.ayahCount; a++) {
      await audioProv.deleteDownloadedAyah(
        reciterId: audioState.reciterId,
        surahNumber: surah.number,
        ayahNumber: a,
      );
    }

    final bytes = await audioProv.getDownloadedBytes(reciterId: audioState.reciterId);
    if (mounted) {
      setState(() {
        _downloadedSurahs[surah.number] = false;
        _reciterStorageBytes[audioState.reciterId] = bytes;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic ? 'تم حذف ملفات السورة بنجاح.' : 'Surah audio deleted.',
          ),
        ),
      );
    }
  }

  Future<void> _clearReciterStorage(String reciterId, String reciterName) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final audioProv = ref.read(audioProvider);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'حذف جميع تلاوات القارئ' : 'Delete All Reciter Audio'),
        content: Text(
          isArabic
              ? 'هل ترغب في حذف كافة التلاوات المحملة للقارئ $reciterName لتوفير المساحة بالكامل؟'
              : 'Delete all downloaded recitation files for $reciterName?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(isArabic ? 'حذف الكل' : 'Delete All'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await audioProv.deleteReciterAudio(reciterId: reciterId);
    final bytes = await audioProv.getDownloadedBytes(reciterId: reciterId);

    if (mounted) {
      setState(() {
        _reciterStorageBytes[reciterId] = bytes;
        _downloadedSurahs.clear();
      });
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final audioState = ref.watch(quranAudioControllerProvider);
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'القرّاء والتنزيلات' : 'Reciters & Downloads',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                // 1. Info Banner
                _isLicensingGated
                    ? Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(
                            color: Colors.amber.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.policy_outlined, color: Colors.amber, size: 24),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isArabic ? 'التلاوات الصوتية والتنزيل' : 'Audio Recitations & Downloads',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isArabic
                                  ? 'جاري تحميل التلاوات الصوتية والتأكد من توفر الملفات.'
                                  : 'Audio streaming and downloads are currently withheld pending written redistribution agreements and legal copyright verification, in adherence to NOOR\'s ethical provenance policy.',
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => context.push('/provenance'),
                                icon: const Icon(Icons.verified_outlined, size: 16),
                                label: Text(
                                  isArabic ? 'عرض سجل المصادر والتراخيص' : 'View Provenance Register',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(
                            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.offline_pin,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isArabic
                                    ? 'التطبيق يدعم الاستماع بدون إنترنت. السور التي تقوم بتنزيلها تعمل دائماً في وضع الطيران وبدون شبكة.'
                                    : 'NOOR supports offline listening. Downloaded surahs work in airplane mode without internet.',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                const SizedBox(height: 18),

                // 2. Verified Reciters Section
                Text(
                  _isLicensingGated
                      ? (isArabic ? 'قائمة القرّاء المعتمدين' : 'Verified Reciters')
                      : (isArabic ? 'قائمة القرّاء المعتمدين' : 'Verified Reciters'),
                  style: AppTypography.cardTitle(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                ..._reciters.map((reciter) {
                  final isSelected = !_isLicensingGated && audioState.reciterId == reciter.id;
                  final storageBytes = _reciterStorageBytes[reciter.id] ?? 0;
                  final storageText = _formatBytes(storageBytes);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: _isLicensingGated
                            ? Colors.amber.withValues(alpha: 0.3)
                            : (isSelected
                                ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                : (isDark ? AppColors.darkDivider : AppColors.lightDivider)),
                        width: isSelected ? 2.0 : 1.0,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () async {
                                  if (_isLicensingGated) {
                                    await _showReciterLicensingDialog(reciter);
                                    return;
                                  }
                                  audioCtrl.setReciter(
                                    reciter.id,
                                    reciter.name,
                                    reciter.nameArabic,
                                  );
                                  await _loadData();
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Icon(
                                    _isLicensingGated
                                        ? Icons.lock_clock_outlined
                                        : (isSelected
                                            ? Icons.radio_button_checked
                                            : Icons.radio_button_unchecked),
                                    color: _isLicensingGated
                                        ? Colors.amber
                                        : (isSelected
                                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                            : (isDark ? Colors.white38 : Colors.black38)),
                                    size: 22,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    if (_isLicensingGated) {
                                      await _showReciterLicensingDialog(reciter);
                                      return;
                                    }
                                    audioCtrl.setReciter(
                                      reciter.id,
                                      reciter.name,
                                      reciter.nameArabic,
                                    );
                                    await _loadData();
                                  },
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isArabic && reciter.nameArabic.isNotEmpty
                                            ? reciter.nameArabic
                                            : reciter.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${reciter.quality} • ${reciter.sourceName}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.lightTextSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          if (reciter.availableSurahs != null || reciter.isPartialCollection)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.teal.withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
                                              ),
                                              child: Text(
                                                isArabic
                                                    ? (reciter.isPartialCollection ? 'مجموعة جزئية (${reciter.availableSurahs?.length ?? 0} سورة)' : 'المصحف المرتل كاملاً (114 سورة)')
                                                    : (reciter.isPartialCollection ? 'Partial (${reciter.availableSurahs?.length ?? 0} Surahs)' : 'Complete Quran (114 Surahs)'),
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.teal,
                                                ),
                                              ),
                                            ),
                                          if (reciter.supportsAyahPlayback)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.green.withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.check_circle_outline, size: 10, color: Colors.green),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    isArabic ? 'تلاوة آية بآية وترديد تعليمي' : 'Ayah-by-Ayah & Repetition',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          if (reciter.isStreamingOnly)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.wifi, size: 10, color: Colors.blue),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    isArabic ? 'بث مباشر عالي الجودة' : 'High Quality Audio',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.blue,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          else if (reciter.supportsFullSurahPlayback)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.amber.withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.album_outlined, size: 10, color: Colors.amber),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    isArabic ? 'تلاوة سور كاملة متصلة' : 'Full Surah Continuous',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.amber,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (_isLicensingGated)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    isArabic ? 'غير متاح' : 'Unavailable',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber,
                                    ),
                                  ),
                                )
                              else if (isSelected)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: (isDark ? AppColors.gold : AppColors.tealPrimary)
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    isArabic ? 'المعتمد' : 'Active',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.storage,
                                    size: 16,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isArabic
                                        ? 'المساحة المستخدمة: $storageText'
                                        : 'Storage used: $storageText',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              if (storageBytes > 0)
                                TextButton.icon(
                                  onPressed: () => _clearReciterStorage(
                                    reciter.id,
                                    isArabic ? reciter.nameArabic : reciter.name,
                                  ),
                                  icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                                  label: Text(
                                    isArabic ? 'حذف التلاوات' : 'Clear',
                                    style: const TextStyle(fontSize: 12, color: AppColors.error),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 20),

                // 3. Surah Downloads Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic ? 'تنزيل سور القرآن' : 'Download Surahs',
                      style: AppTypography.cardTitle(context).copyWith(
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                    Text(
                      isArabic
                          ? 'القارئ: ${audioState.reciterNameArabic}'
                          : 'Reciter: ${audioState.reciterName}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Active Downloading Banner
                if (_downloadingSurahNumber != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _downloadStatusText ?? '',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(
                              '${(_downloadProgress * 100).toInt()}%',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: _downloadProgress,
                          backgroundColor: isDark ? Colors.white12 : Colors.black12,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ],
                    ),
                  ),
                ],

                // Search Bar for Surahs
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: isArabic ? 'البحث عن سورة للتنزيل...' : 'Search surahs to download...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Surahs List
                ..._surahs.where((s) {
                  if (_searchQuery.isEmpty) return true;
                  return s.nameArabic.contains(_searchQuery) ||
                      s.nameEnglish.toLowerCase().contains(_searchQuery) ||
                      s.nameTransliteration.toLowerCase().contains(_searchQuery) ||
                      s.number.toString() == _searchQuery;
                }).map((surah) {
                  final activeReciter = _reciters.firstWhere(
                    (r) => r.id == audioState.reciterId,
                    orElse: () => DefaultAudioProvider.anasAdamReciter,
                  );
                  final isSurahAvailable = activeReciter.availableSurahs == null ||
                      activeReciter.availableSurahs!.contains(surah.number);
                  final isDownloaded = _downloadedSurahs[surah.number] ?? false;
                  final isCurrentlyDownloading = _downloadingSurahNumber == surah.number;
                  // Approx size: ~100 KB per ayah at 128 kbps
                  final estMb = (surah.ayahCount * 0.1).clamp(0.5, 99.0);
                  final surahLicense = isSurahAvailable
                      ? activeReciter.getSurahLicense(surah.number)
                      : (isArabic ? 'غير متوفرة في المجموعة' : 'Not in collection');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDownloaded
                            ? (isDark ? AppColors.gold.withValues(alpha: 0.4) : AppColors.tealPrimary.withValues(alpha: 0.3))
                            : (isDark ? AppColors.darkDivider : AppColors.lightDivider),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.1),
                          ),
                          child: Text(
                            '${surah.number}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic ? 'سورة ${surah.nameArabic}' : 'Surah ${surah.nameTransliteration}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              Text(
                                isArabic
                                    ? '${surah.ayahCount} آية • الحجم المتوقع: ~${estMb.toStringAsFixed(1)} ميجابايت'
                                    : '${surah.ayahCount} verses • Est: ~${estMb.toStringAsFixed(1)} MB',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: (!isSurahAvailable
                                              ? Colors.grey
                                              : (surahLicense.contains('CC0')
                                                  ? Colors.teal
                                                  : Colors.amber))
                                          .withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: (!isSurahAvailable
                                                ? Colors.grey
                                                : (surahLicense.contains('CC0')
                                                    ? Colors.teal
                                                    : Colors.amber))
                                            .withValues(alpha: 0.45),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      surahLicense.contains('CC0') ? 'CC0' : (surahLicense.contains('CC BY') ? 'CC BY-SA' : (isArabic ? 'مرخص معتمد' : 'Verified')),
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: !isSurahAvailable
                                            ? (isDark ? Colors.grey[400] : Colors.grey[700])
                                            : (surahLicense.contains('CC0')
                                                ? (isDark ? Colors.tealAccent : Colors.teal[800])
                                                : (isDark ? Colors.amberAccent : Colors.amber[900])),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (isCurrentlyDownloading) ...[
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ] else if (isDownloaded) ...[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.offline_pin, size: 14, color: Colors.green),
                                    const SizedBox(width: 4),
                                    Text(
                                      isArabic ? 'محملة' : 'Ready',
                                      style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                tooltip: isArabic ? 'حذف' : 'Delete',
                                onPressed: () => _deleteSurah(surah),
                              ),
                            ],
                          ),
                        ] else if (!isSurahAvailable) ...[
                          FilledButton.tonalIcon(
                            onPressed: () => _showSurahNotInCollectionDialog(surah, activeReciter),
                            icon: const Icon(
                              Icons.block,
                              size: 16,
                            ),
                            label: Text(
                              isArabic ? 'غير متوفرة' : 'Unavailable',
                              style: const TextStyle(fontSize: 12),
                            ),
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            ),
                          ),
                        ] else if (activeReciter.isStreamingOnly) ...[
                          FilledButton.tonalIcon(
                            onPressed: () => _showStreamingOnlyDialog(activeReciter),
                            icon: const Icon(Icons.wifi, size: 16, color: Colors.blue),
                            label: Text(
                              isArabic ? 'بث مباشر' : 'Streaming',
                              style: const TextStyle(fontSize: 12, color: Colors.blue),
                            ),
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            ),
                          ),
                        ] else ...[
                          FilledButton.tonalIcon(
                            onPressed: _isLicensingGated
                                ? () => _showDownloadUnavailableDialog(surah)
                                : (_downloadingSurahNumber != null
                                    ? null
                                    : () => _downloadSurah(surah)),
                            icon: Icon(
                              _isLicensingGated ? Icons.lock_outline : Icons.download_rounded,
                              size: 16,
                            ),
                            label: Text(
                              _isLicensingGated
                                  ? (isArabic ? 'غير متاح' : 'Unavailable')
                                  : (isArabic ? 'تنزيل' : 'Download'),
                              style: const TextStyle(fontSize: 12),
                            ),
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
