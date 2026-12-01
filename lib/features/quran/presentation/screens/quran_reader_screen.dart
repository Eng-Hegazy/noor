import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../services/quran/quran_search_service.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ayah_rosette.dart';
import '../../../../core/widgets/page_boundary_divider.dart';
import '../../../../data/database/drift/noor_database.dart' as db;
import '../../../../domain/entities/ayah.dart';
import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../application/quran_audio_controller.dart';
import '../widgets/quran_audio_player_bar.dart';
import 'reciters_downloads_screen.dart';
import '../widgets/reciter_selector_sheet.dart';
import '../widgets/mushaf_continuous_view.dart';
import '../../../../data/models/user_note.dart';
import '../../../../data/repositories/user_notes_repository.dart';
import '../../../sharing/presentation/screens/sharing_home_screen.dart';
import '../../../../data/repositories/quran_repository.dart';
import '../../../../domain/entities/translation.dart';
import '../../../../core/utils/quran_text_utils.dart';
import '../../../../services/audio/audio_providers.dart';
import '../../../../services/audio/default_audio_provider.dart';
import '../../../../services/audio/anas_adam_catalog.dart';
import '../../../../core/utils/perf_tracker.dart';

/// User-selectable Quran reading presentation modes.
enum QuranReadingMode {
  /// The existing ayah-by-ayah Quran mode (completely unchanged).
  ayahByAyah,

  /// Separate optional continuous Mushaf-style page layout mode.
  mushaf,
}

/// The accessible Verse-Flow Qur'an reader screen.
///
/// Features:
/// 1. True Uthmani script typography rendered via bundled Amiri Quran font
/// 2. Natural RTL right-aligned text flow (eliminated distorted `TextAlign.justify`)
/// 3. Canonical single-Basmala presentation (stripped duplicate from Ayah 1 of Surahs 2-114)
/// 4. Offline English translation layer (The Clear Quran by Talal Itani, CC BY-ND 4.0 with commercial waiver) toggleable per user preference
/// 5. Variable verse font sizing (20sp to 32sp)
/// 6. Clean RTL navigation with end-of-surah traversal controls
class QuranReaderScreen extends ConsumerStatefulWidget {
  const QuranReaderScreen({
    this.initialSurahNumber = 1,
    this.initialAyahNumber = 1,
    super.key,
  });

  final int initialSurahNumber;
  final int initialAyahNumber;

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  late int _currentSurahNumber;
  late int _targetAyahNumber;
  late ScrollController _scrollController;
  final Map<int, GlobalKey> _ayahKeys = {};
  Timer? _scrollDebounceTimer;
  List<Ayah> _ayahs = [];
  Map<int, String> _translations = {};
  Map<int, String> _transliterations = {};
  db.Surah? _surahMetadata;
  db.Surah? _prevSurahMetadata;
  db.Surah? _nextSurahMetadata;
  bool _isLoading = true;
  String? _errorMessage;
  bool? _showTranslationOverride;
  final String _selectedTranslationId = DatabaseQuranRepository.defaultTranslationId;
  bool _showTransliteration = false;
  bool _showArabicInEnglishMode = true;
  double _fontSize = 24.0;
  bool _memorizationMode = false;
  bool _isFocusedMode = false;
  QuranReadingMode _readingMode = QuranReadingMode.ayahByAyah;
  bool _userExplicitlyToggledMode = false;
  int? _selectedAyahNumber;
  final Set<int> _revealedAyahs = {};
  int _currentVisibleAyahIndex = 0;

  bool _resolvedShowTranslation(bool isArabic) =>
      _showTranslationOverride ?? !isArabic;

  static const String _basmalaUthmani = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';

  @override
  void initState() {
    super.initState();
    _currentSurahNumber = widget.initialSurahNumber;
    _targetAyahNumber = widget.initialAyahNumber;
    _scrollController = ScrollController();
    _scrollController.addListener(_onScrollDebounced);
    _loadReadingModePreference();
    _loadSurah(_currentSurahNumber, targetAyahNumber: _targetAyahNumber);
  }

  Future<void> _loadReadingModePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeStr = prefs.getString('quran_reading_mode');
      if (!_userExplicitlyToggledMode && mounted) {
        if (modeStr == 'mushaf') {
          setState(() {
            _readingMode = QuranReadingMode.mushaf;
          });
        } else if (modeStr == 'ayah_by_ayah') {
          setState(() {
            _readingMode = QuranReadingMode.ayahByAyah;
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _toggleReadingMode() async {
    PerfTracker.start('ToggleReadingMode');
    _userExplicitlyToggledMode = true;
    final newMode = _readingMode == QuranReadingMode.mushaf
        ? QuranReadingMode.ayahByAyah
        : QuranReadingMode.mushaf;

    final activeAudio = ref.read(quranAudioControllerProvider);
    if (activeAudio.currentAyahNumber != null &&
        activeAudio.currentSurahNumber == _currentSurahNumber) {
      _selectedAyahNumber = activeAudio.currentAyahNumber;
      _targetAyahNumber = activeAudio.currentAyahNumber!;
    } else if (_readingMode == QuranReadingMode.ayahByAyah && _ayahs.isNotEmpty) {
      final safeIdx = _currentVisibleAyahIndex.clamp(0, _ayahs.length - 1);
      _selectedAyahNumber = _ayahs[safeIdx].ayahNumberInSurah;
    } else if (_readingMode == QuranReadingMode.mushaf && _selectedAyahNumber != null) {
      _targetAyahNumber = _selectedAyahNumber!;
    }

    setState(() {
      _readingMode = newMode;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      PerfTracker.finish('ToggleReadingMode', 'SwitchedTo_${newMode.name}');
    });

    if (newMode == QuranReadingMode.ayahByAyah && _targetAyahNumber > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        final key = _ayahKeys[_targetAyahNumber];
        if (key?.currentContext != null) {
          Scrollable.ensureVisible(
            key!.currentContext!,
            duration: const Duration(milliseconds: 300),
            alignment: 0.1,
          );
        }
      });
    }

    unawaited(
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString(
          'quran_reading_mode',
          newMode == QuranReadingMode.mushaf ? 'mushaf' : 'ayah_by_ayah',
        );
      }).catchError((_) {}),
    );
  }

  @override
  void didUpdateWidget(covariant QuranReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSurahNumber != widget.initialSurahNumber ||
        oldWidget.initialAyahNumber != widget.initialAyahNumber) {
      _loadSurah(widget.initialSurahNumber, targetAyahNumber: widget.initialAyahNumber);
    }
  }

  @override
  void dispose() {
    _scrollDebounceTimer?.cancel();
    _scrollController.removeListener(_onScrollDebounced);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScrollDebounced() {
    if (!_scrollController.hasClients || !_scrollController.position.isScrollingNotifier.value) return;
    _scrollDebounceTimer?.cancel();
    _scrollDebounceTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || _ayahs.isEmpty || !_scrollController.hasClients) return;
      final scrollOffset = _scrollController.offset;
      final maxScroll = _scrollController.position.maxScrollExtent;
      if (maxScroll <= 0) return;
      final fraction = (scrollOffset / maxScroll).clamp(0.0, 1.0);
      final estimatedAyahIndex = (fraction * (_ayahs.length - 1)).round();
      final currentAyah = _ayahs[estimatedAyahIndex].ayahNumberInSurah;
      if (mounted) {
        setState(() {
          _currentVisibleAyahIndex = estimatedAyahIndex;
        });
      }
      ref.read(lastReadAyahProvider.notifier).saveLastRead(
            surahNumber: _currentSurahNumber,
            ayahNumber: currentAyah,
          );
    });
  }

  Future<void> _loadSurah(int surahNumber, {int targetAyahNumber = 1}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _targetAyahNumber = targetAyahNumber;
      _ayahKeys.clear();
      _revealedAyahs.clear();
    });

    PerfTracker.step('OpenQuranReader_Surah$surahNumber', 'loadSurah_start');
    try {
      final repo = ref.read(quranRepositoryProvider);

      final t0 = PerfTracker.elapsedMs;
      // Concurrently fetch surah ayahs, metadata, adjacent surahs, and translations
      final loadResults = await Future.wait([
        repo.getSurah(surahNumber).then((res) {
          PerfTracker.step('OpenQuranReader_Surah$surahNumber', 'getSurah_done(${res.length} ayahs) took ${PerfTracker.elapsedMs - t0}ms');
          return res;
        }),
        repo.getSurahMetadata(surahNumber),
        surahNumber > 1 ? repo.getSurahMetadata(surahNumber - 1) : Future.value(null),
        surahNumber < 114 ? repo.getSurahMetadata(surahNumber + 1) : Future.value(null),
        repo.getTranslationsForSurah(
          surahNumber,
          'en',
          translationId: _selectedTranslationId,
        ).then((res) {
          PerfTracker.step('OpenQuranReader_Surah$surahNumber', 'getTranslations_done(${res.length} trans) took ${PerfTracker.elapsedMs - t0}ms');
          return res;
        }),
      ]);
      PerfTracker.step('OpenQuranReader_Surah$surahNumber', 'FutureWait_done total ${PerfTracker.elapsedMs - t0}ms');

      final ayahs = loadResults[0] as List<Ayah>;
      final metadata = loadResults[1] as db.Surah?;
      final prev = loadResults[2] as db.Surah?;
      final next = loadResults[3] as db.Surah?;
      final transList = loadResults[4] as List<TranslationText>;

      final transMap = <int, String>{};
      for (final t in transList) {
        final parts = t.contentId.split(':');
        if (parts.length >= 3) {
          final aNum = int.tryParse(parts[2]);
          if (aNum != null) {
            transMap[aNum] = t.text;
          }
        }
      }

      // Lazy-load transliterations only if enabled by user (saves CPU on cold load)
      final translitMap = <int, String>{};
      if (_showTransliteration) {
        final translitList = await repo.getTransliterationsForSurah(surahNumber);
        for (final t in translitList) {
          final parts = t.contentId.split(':');
          if (parts.length >= 3) {
            final aNum = int.tryParse(parts[2]);
            if (aNum != null) {
              translitMap[aNum] = t.text;
            }
          }
        }
      }

      // Save last read position in SQLite and notify listeners asynchronously
      unawaited(
        ref.read(lastReadAyahProvider.notifier).saveLastRead(
          surahNumber: surahNumber,
          ayahNumber: targetAyahNumber,
        ),
      );

      if (mounted) {
        setState(() {
          _currentSurahNumber = surahNumber;
          _ayahs = ayahs;
          _currentVisibleAyahIndex =
              (targetAyahNumber - 1).clamp(0, ayahs.isNotEmpty ? ayahs.length - 1 : 0);
          _translations = transMap;
          _transliterations = translitMap;
          _surahMetadata = metadata;
          _prevSurahMetadata = prev;
          _nextSurahMetadata = next;
          _isLoading = false;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          PerfTracker.finish('OpenQuranReader_Surah$surahNumber', 'ReaderScreenUsable_ayahs=${_ayahs.length}');
          if (!mounted || !_scrollController.hasClients) return;
          if (targetAyahNumber > 1) {
            final key = _ayahKeys[targetAyahNumber];
            if (key?.currentContext != null) {
              Scrollable.ensureVisible(
                key!.currentContext!,
                duration: const Duration(milliseconds: 300),
                alignment: 0.1,
              );
            } else {
              final total = _ayahs.isNotEmpty ? _ayahs.length : 1;
              final fraction = (targetAyahNumber - 1) / total;
              final maxScroll = _scrollController.position.maxScrollExtent;
              _scrollController.jumpTo((fraction * maxScroll).clamp(0.0, maxScroll));
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final retryKey = _ayahKeys[targetAyahNumber];
                if (retryKey?.currentContext != null) {
                  Scrollable.ensureVisible(
                    retryKey!.currentContext!,
                    duration: const Duration(milliseconds: 200),
                    alignment: 0.1,
                  );
                }
              });
            }
          } else {
            if (_scrollController.hasClients && _scrollController.offset != 0) {
              _scrollController.jumpTo(0);
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }


  /// Extracts the canonical verse text without duplicated Basmala.
  ///
  /// For Surahs 2..114 (except 9), Tanzil prepends the Basmala to Ayah 1.
  /// Since the header displays the Basmala, we strip it from the first verse body.
  String _getDisplayArabicText(Ayah ayah) {
    return QuranTextUtils.stripOpeningBasmalaIfNeeded(
      ayah.arabicText,
      surahNumber: _currentSurahNumber,
      ayahNumber: ayah.ayahNumberInSurah,
    );
  }

  Future<void> _handlePlayAyahAudio(Ayah ayah) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
    final audioState = ref.read(quranAudioControllerProvider);
    final audioProv = ref.read(audioProvider);
    final reciters = await audioProv.getAvailableReciters();
    final currentReciter = reciters.firstWhere(
      (r) => r.id == audioState.reciterId,
      orElse: () => DefaultAudioProvider.anasAdamReciter,
    );

    if (currentReciter.supportsAyahPlayback) {
      await audioCtrl.playAyah(_currentSurahNumber, ayah.ayahNumberInSurah);
      return;
    }

    if (!mounted) return;

    // Current verified open-licensed reciters (Aaqib Azeez, Anas Adam) provide continuous full-Surah recitations.
    // Segmented ayah-by-ayah cuts are not available under verified open redistribution licenses.
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.info_outline, size: 36, color: AppColors.gold),
        title: Text(
          isArabic ? 'تلاوة السورة المتصلة' : 'Continuous Surah Recitation',
          textAlign: TextAlign.center,
        ),
        content: Text(
          isArabic
              ? 'التسجيل الصوتي المعتمد حالياً للقارئ (${audioState.reciterNameArabic}) متوفر كسورة كاملة متصلة وليس مقاطع مجزأة لكل آية على حدة، التزاماً برخصة التسجيل الأصلي. هل ترغب في الاستماع إلى تلاوة السورة كاملة؟'
              : 'The verified recitation by ${audioState.reciterName} is recorded as a continuous complete Surah rather than segmented individual verse cuts. Would you like to play the full Surah recitation?',
          style: const TextStyle(fontSize: 14, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(ctx);
              showReciterSelectorBottomSheet(context, ref);
            },
            child: Text(isArabic ? 'تغيير القارئ' : 'Change Reciter'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              audioCtrl.playFullSurah(_currentSurahNumber);
            },
            icon: const Icon(Icons.play_arrow),
            label: Text(isArabic ? 'تشغيل السورة كاملة' : 'Play Full Surah'),
          ),
        ],
      ),
    );
  }

  void _showAyahActions(Ayah ayah, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final repo = ref.read(quranRepositoryProvider);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetContext) {
        return FutureBuilder<bool>(
          future: repo.isBookmarked(ayah.contentId),
          builder: (fbContext, snapshot) {
            final isBookmarked = snapshot.data ?? false;
            final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.85;

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: SingleChildScrollView(
                  padding: AppSpacing.screenPadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      isArabic
                          ? 'سُورَةُ ${_surahMetadata?.nameArabic ?? ""} • الآية ${ayah.ayahNumberInSurah}'
                          : 'Surah ${_surahMetadata?.nameTransliteration ?? ""} • Ayah ${ayah.ayahNumberInSurah}',
                      style: AppTypography.cardTitle(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      isArabic
                          ? 'الجزء ${ayah.juz} • الصفحة ${ayah.page}'
                          : 'Juz ${ayah.juz} • Page ${ayah.page}',
                      style: AppTypography.caption(context),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.play_circle_outline,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(
                        isArabic ? 'استماع لتلاوة الآية' : 'Play Ayah Recitation',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        ref.watch(quranAudioControllerProvider).reciterId == AnasAdamCatalog.reciterId
                            ? (isArabic
                                ? 'تسجيل مرخص بصوت أنس آدم (CC BY-SA 4.0)'
                                : 'Verified licensed audio by Anasskoko (CC BY-SA 4.0)')
                            : (isArabic
                                ? 'بصوت ${ref.watch(quranAudioControllerProvider).reciterNameArabic}'
                                : 'Recited by ${ref.watch(quranAudioControllerProvider).reciterName}'),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.goldMuted : AppColors.tealPrimary,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _handlePlayAyahAudio(ayah);
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.album_outlined,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(
                        isArabic ? 'استماع للسورة كاملة' : 'Play Full Surah',
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        isArabic
                            ? 'تشغيل سورة ${_surahMetadata?.nameArabic ?? ""} كاملة متصلة'
                            : 'Play entire Surah ${_surahMetadata?.nameTransliteration ?? ""}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        ref.read(quranAudioControllerProvider.notifier).playFullSurah(ayah.surahNumber);
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.school_outlined,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(isArabic ? 'تعلّم النطق والتجويد (تكرار الآية)' : 'Learn Pronunciation & Practice'),
                      subtitle: Text(
                        isArabic
                            ? 'نطق لاتيني صوتي مع تكرار الاستماع والتحكم بالسرعة'
                            : 'Phonetic transliteration, repeat controls, and slow audio',
                        style: const TextStyle(fontSize: 11),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        final displayText = _getDisplayArabicText(ayah);
                        final translation = _translations[ayah.ayahNumberInSurah];
                        final transliteration = _transliterations[ayah.ayahNumberInSurah];
                        _showPronunciationLearningModal(
                          ayah,
                          displayText,
                          translation,
                          transliteration,
                          context,
                        );
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.bookmark_added_outlined,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(
                        isArabic ? 'تحديد كآخر موضع قراءة' : 'Set as Last Read Position',
                      ),
                      onTap: () async {
                        await ref.read(lastReadAyahProvider.notifier).saveLastRead(
                          surahNumber: ayah.surahNumber,
                          ayahNumber: ayah.ayahNumberInSurah,
                        );
                        if (context.mounted) {
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isArabic
                                    ? 'تم حفظ آخر موضع قراءة: الآية ${ayah.ayahNumberInSurah}'
                                    : 'Last read saved: Ayah ${ayah.ayahNumberInSurah}',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add_outlined,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(
                        isBookmarked
                            ? (isArabic ? 'إزالة الفاصلة' : 'Remove Bookmark')
                            : (isArabic ? 'حفظ الفاصلة' : 'Add Bookmark'),
                      ),
                      onTap: () async {
                        if (isBookmarked) {
                          await ref.read(bookmarksProvider.notifier).removeBookmark(ayah.contentId);
                        } else {
                          await ref.read(bookmarksProvider.notifier).addBookmark(contentId: ayah.contentId);
                        }
                        if (context.mounted) {
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isBookmarked
                                    ? (isArabic ? 'تمت إزالة الفاصلة' : 'Bookmark removed')
                                    : (isArabic ? 'تم حفظ الفاصلة' : 'Bookmark saved'),
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.edit_note,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(
                        isArabic ? 'تدوين خاطرة وتأملات على الآية' : 'Ayah Reflection / Personal Note',
                      ),
                      subtitle: Text(
                        isArabic
                            ? 'سجل ما فتح الله به عليك من تدبر وفوائد'
                            : 'Save your personal reflections & action items',
                        style: const TextStyle(fontSize: 11),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showAyahNoteModal(context, ayah, isArabic, isDark);
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.copy_outlined,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(isArabic ? 'نسخ الآية الكريمة' : 'Copy Arabic Text'),
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: ayah.arabicText));
                        if (context.mounted) {
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isArabic
                                    ? 'تم نسخ الآية إلى الحافظة'
                                    : 'Ayah text copied to clipboard',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.palette_outlined,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(isArabic ? 'تصميم بطاقة مشاركة للآية' : 'Generate Share Card'),
                      subtitle: Text(
                        isArabic
                            ? 'بطاقة أنيقة بخط أميري وتصميم زمردي وذهبي مع حفظ صورة PNG'
                            : 'Custom card with Amiri script & PNG image export',
                        style: const TextStyle(fontSize: 11),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            _openShareCardStudio(context, ayah);
                          }
                        });
                      },
                    ),
                    if (_transliterations[ayah.ayahNumberInSurah] != null)
                      ListTile(
                        leading: Icon(
                          Icons.record_voice_over_outlined,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                        title: Text(isArabic ? 'نسخ النطق باللاتينية' : 'Copy Pronunciation'),
                        onTap: () async {
                          final text = _transliterations[ayah.ayahNumberInSurah]!;
                          await Clipboard.setData(ClipboardData(text: text));
                          if (context.mounted) {
                            Navigator.pop(sheetContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isArabic
                                      ? 'تم نسخ النطق إلى الحافظة'
                                      : 'Pronunciation copied to clipboard',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                    if (_translations[ayah.ayahNumberInSurah] != null)
                      ListTile(
                        leading: Icon(
                          Icons.translate,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                        title: Text(isArabic ? 'نسخ ترجمة المعنى (طلال عيتاني)' : 'Copy Translation (ClearQuran)'),
                        onTap: () async {
                          final text = _translations[ayah.ayahNumberInSurah]!;
                          await Clipboard.setData(ClipboardData(text: text));
                          if (context.mounted) {
                            Navigator.pop(sheetContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isArabic
                                      ? 'تم نسخ الترجمة إلى الحافظة'
                                      : 'Translation copied to clipboard',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

  void _openShareCardStudio(BuildContext context, Ayah initialAyah) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totalAyahs = _surahMetadata?.ayahCount ?? _ayahs.length;

    int startAyah = initialAyah.ayahNumberInSurah;
    int endAyah = initialAyah.ayahNumberInSurah;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setSheetState) {
            final rangeCount = endAyah - startAyah + 1;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isArabic ? 'تحديد نطاق الآيات للمشاركة' : 'Select Ayah Range to Share',
                      style: AppTypography.cardTitle(dialogCtx).copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isArabic
                          ? 'سورة ${_surahMetadata?.nameArabic ?? ""} (إجمالي الآيات: $totalAyahs)'
                          : 'Surah ${_surahMetadata?.nameTransliteration ?? ""} ($totalAyahs verses)',
                      style: AppTypography.caption(dialogCtx).copyWith(
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),

                    // Range selection controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Start Ayah
                        Column(
                          children: [
                            Text(isArabic ? 'من آية' : 'From Ayah', style: AppTypography.caption(dialogCtx)),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: startAyah > 1
                                      ? () => setSheetState(() {
                                            startAyah--;
                                          })
                                      : null,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: isDark ? AppColors.gold : AppColors.tealPrimary),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$startAyah',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: startAyah < totalAyahs
                                      ? () => setSheetState(() {
                                            if (startAyah < endAyah) {
                                              startAyah++;
                                            } else if (endAyah < totalAyahs) {
                                              startAyah++;
                                              endAyah++;
                                            }
                                          })
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),

                        // End Ayah
                        Column(
                          children: [
                            Text(isArabic ? 'إلى آية' : 'To Ayah', style: AppTypography.caption(dialogCtx)),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: endAyah > 1
                                      ? () => setSheetState(() {
                                            if (endAyah > startAyah) {
                                              endAyah--;
                                            } else if (startAyah > 1) {
                                              startAyah--;
                                              endAyah--;
                                            }
                                          })
                                      : null,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: isDark ? AppColors.gold : AppColors.tealPrimary),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$endAyah',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: (endAyah < totalAyahs && (endAyah - startAyah + 1) < 10)
                                      ? () => setSheetState(() {
                                            endAyah++;
                                          })
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                    Text(
                      rangeCount == 1
                          ? (isArabic ? 'مشاركة الآية $startAyah فقط' : 'Sharing Ayah $startAyah only')
                          : (isArabic
                              ? 'سيتم تضمين $rangeCount آيات ($startAyah إلى $endAyah)${rangeCount >= 10 ? " • الحد الأقصى للمشاركة: 10 آيات" : ""}'
                              : 'Includes $rangeCount verses (Ayat $startAyah to $endAyah)${rangeCount >= 10 ? " • Max limit: 10 verses" : ""}'),
                      style: AppTypography.bodySmall(dialogCtx).copyWith(
                        color: rangeCount >= 10
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        fontWeight: rangeCount >= 10 ? FontWeight.w600 : FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                        foregroundColor: isDark ? Colors.black : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      onPressed: () {
                        final selectedAyahs = _ayahs
                            .where((a) => a.ayahNumberInSurah >= startAyah && a.ayahNumberInSurah <= endAyah)
                            .toList();

                        final verseList = selectedAyahs.map((a) {
                          final cleanAyahText = QuranTextUtils.stripOpeningBasmalaIfNeeded(
                            a.arabicText,
                            surahNumber: a.surahNumber,
                            ayahNumber: a.ayahNumberInSurah,
                          );
                          return ShareAyahVerse(
                            ayahNumber: a.ayahNumberInSurah,
                            arabicText: cleanAyahText,
                            englishText: _translations[a.ayahNumberInSurah],
                          );
                        }).toList();

                        final arabicText = verseList.length > 1
                            ? verseList.map((v) => '${v.arabicText} \uFD3E${AyahRosette.toArabicDigits(v.ayahNumber)}\uFD3F').join(' ')
                            : (verseList.isNotEmpty ? verseList.first.arabicText : '');

                        final englishText = [
                          for (int i = startAyah; i <= endAyah; i++)
                            _translations[i] ?? '',
                        ].where((t) => t.isNotEmpty).join(' ');

                        final refStr = isArabic
                            ? 'سورة ${_surahMetadata?.nameArabic ?? ""} [${startAyah == endAyah ? "$startAyah" : "$startAyah-$endAyah"}]'
                            : 'Surah ${_surahMetadata?.nameTransliteration ?? ""} [${initialAyah.surahNumber}:${startAyah == endAyah ? "$startAyah" : "$startAyah-$endAyah"}]';
                        final narratorStr = isArabic
                            ? 'سورة ${_surahMetadata?.nameArabic ?? ""} • ${startAyah == endAyah ? "الآية $startAyah" : "الآيات $startAyah-$endAyah"}'
                            : 'Surah ${_surahMetadata?.nameTransliteration ?? ""} • ${startAyah == endAyah ? "Ayah $startAyah" : "Ayat $startAyah-$endAyah"}';

                        final payload = ShareCardPayload(
                          contentType: ShareContentType.ayah,
                          surahNumber: initialAyah.surahNumber,
                          surahNameArabic: _surahMetadata?.nameArabic,
                          surahNameEnglish: _surahMetadata?.nameTransliteration,
                          startAyah: startAyah,
                          endAyah: endAyah,
                          arabicText: arabicText,
                          englishText: englishText,
                          reference: refStr,
                          narratorArabic: narratorStr,
                          verseList: verseList,
                        );

                        Navigator.pop(dialogCtx);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            this.context.push(
                              '/sharing',
                              extra: payload,
                            );
                          }
                        });
                      },
                      icon: const Icon(Icons.palette_outlined, size: 20),
                      label: Text(
                        isArabic ? 'فتح صانع البطاقات' : 'Open Card Studio',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showCustomRepeatDialog(BuildContext context, WidgetRef ref) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final curCount = ref.read(quranAudioControllerProvider).repeatCount;
    final textCtrl = TextEditingController(text: curCount.toString());

    final count = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'تحديد تكرار مخصص' : 'Custom Repeat Count'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic
                  ? 'أدخل عدد مرات تكرار الآية الكريمة (١ - ٩٩):'
                  : 'Enter number of repetitions for this verse (1 - 99):',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textCtrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                suffixText: isArabic ? 'مرات' : 'times',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final val = int.tryParse(textCtrl.text.trim());
              if (val != null && val >= 1 && val <= 99) {
                Navigator.pop(ctx, val);
              }
            },
            child: Text(isArabic ? 'تأكيد' : 'Confirm'),
          ),
        ],
      ),
    );

    if (count != null) {
      ref.read(quranAudioControllerProvider.notifier).setRepeatCount(count);
    }
  }

  void _showPronunciationLearningModal(
    Ayah ayah,
    String displayText,
    String? translation,
    String? transliteration,
    BuildContext context,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, _) {
            final audioState = ref.watch(quranAudioControllerProvider);
            final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
            final isFullSurahOnlyReciter = audioState.reciterId == AnasAdamCatalog.reciterId;
            final isCurrentPlaying = audioState.isPlaying &&
                audioState.currentSurahNumber == ayah.surahNumber &&
                audioState.currentAyahNumber == ayah.ayahNumberInSurah;
            final isThisAyahActive = audioState.currentSurahNumber == ayah.surahNumber &&
                audioState.currentAyahNumber == ayah.ayahNumberInSurah;

            final maxHeight = MediaQuery.sizeOf(ctx).height * 0.85;

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Header title & Reciters screen shortcut
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            isArabic
                                ? 'تعلّم النطق والترديد • الآية ${ayah.ayahNumberInSurah}'
                                : 'Learn Pronunciation • Ayah ${ayah.ayahNumberInSurah}',
                            style: AppTypography.cardTitle(context).copyWith(
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.download_for_offline_outlined, size: 20),
                          tooltip: isArabic ? 'القرّاء والتنزيلات' : 'Reciters & Downloads',
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const RecitersDownloadsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    AccessibleTapTarget(
                      semanticLabel: isArabic ? 'تغيير القارئ' : 'Change reciter',
                      onTap: () => showReciterSelectorBottomSheet(context, ref),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              isArabic
                                  ? 'القارئ: ${audioState.reciterNameArabic}'
                                  : 'Reciter: ${audioState.reciterName}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.swap_horiz,
                            size: 16,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Arabic Text Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceSubtle
                            : AppColors.tealPrimary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        displayText,
                        style: const TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: 22,
                          height: 2.2,
                        ),
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Transliteration Card (Phonetic)
                    if (transliteration != null && transliteration.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    isArabic ? 'النطق الصوتي باللاتينية (ALA-LC)' : 'Phonetic Transliteration',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: transliteration));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isArabic ? 'تم نسخ النطق' : 'Pronunciation copied',
                                        ),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.copy, size: 13),
                                      const SizedBox(width: 4),
                                      Text(
                                        isArabic ? 'نسخ' : 'Copy',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              transliteration,
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 15,
                                height: 1.45,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                              textDirection: TextDirection.ltr,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Translation Card
                    if (translation != null && translation.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          translation,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Learning Audio Controls: Repeat count & Speed
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runAlignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        // Repeat Selector
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              isArabic ? 'التكرار: ' : 'Repeat: ',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            ...[1, 3, 5, 10].map((count) {
                              final isCur = audioState.repeatCount == count;
                              return ChoiceChip(
                                label: Text('${count}x', style: const TextStyle(fontSize: 11)),
                                selected: isCur,
                                onSelected: (_) => audioCtrl.setRepeatCount(count),
                                visualDensity: VisualDensity.compact,
                              );
                            }),
                            if (![1, 3, 5, 10].contains(audioState.repeatCount))
                              ChoiceChip(
                                label: Text('${audioState.repeatCount}x', style: const TextStyle(fontSize: 11)),
                                selected: true,
                                onSelected: (_) => _showCustomRepeatDialog(context, ref),
                                visualDensity: VisualDensity.compact,
                              ),
                            ActionChip(
                              avatar: const Icon(Icons.edit, size: 12),
                              label: Text(isArabic ? 'مخصص...' : 'Custom...', style: const TextStyle(fontSize: 11)),
                              onPressed: () => _showCustomRepeatDialog(context, ref),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        // Speed Selector
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              isArabic ? 'السرعة: ' : 'Speed: ',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            ChoiceChip(
                              label: const Text('0.75x', style: TextStyle(fontSize: 11)),
                              selected: audioState.speed == 0.75,
                              onSelected: (_) => audioCtrl.setSpeed(0.75),
                              visualDensity: VisualDensity.compact,
                            ),
                            ChoiceChip(
                              label: const Text('1.0x', style: TextStyle(fontSize: 11)),
                              selected: audioState.speed == 1.0,
                              onSelected: (_) => audioCtrl.setSpeed(1.0),
                              visualDensity: VisualDensity.compact,
                            ),
                            ChoiceChip(
                              label: const Text('1.25x', style: TextStyle(fontSize: 11)),
                              selected: audioState.speed == 1.25,
                              onSelected: (_) => audioCtrl.setSpeed(1.25),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Pause between repetitions (0s, 1s, 2s, 3s, 5s)
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          isArabic ? 'فاصل بين التكرارات: ' : 'Pause between repeats: ',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        ...[0, 1, 2, 3, 5].map((sec) {
                          final isCur = audioState.repeatDelaySeconds == sec;
                          return ChoiceChip(
                            label: Text(
                              sec == 0
                                  ? (isArabic ? 'بدون فاصل' : 'None')
                                  : (isArabic ? '$sec ث' : '${sec}s'),
                              style: const TextStyle(fontSize: 10),
                            ),
                            selected: isCur,
                            onSelected: (_) => audioCtrl.setRepeatDelaySeconds(sec),
                            visualDensity: VisualDensity.compact,
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Learning Audio Playback Status & Primary Action
                    if (isFullSurahOnlyReciter) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.info_outline, size: 18, color: Colors.amber),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isArabic
                                        ? 'القارئ الحالي مسجل بالسور الكاملة (${audioState.reciterNameArabic})'
                                        : 'Current reciter is full-surah recording (${audioState.reciterName})',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isArabic
                                  ? 'تلاوة القارئ الحالي مسجلة بالسور الكاملة. التسجيلات المجزأة آية بآية غير متوفرة حالياً بتراخيص إعادة توزيع حرة ومحققة.'
                                  : 'Current reciter provides complete full-Surah recordings. Segmented ayah-by-ayah cuts are currently not available under verified open redistribution licenses.',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    audioCtrl.playSurah(_currentSurahNumber);
                                  },
                                  icon: const Icon(Icons.play_arrow, size: 16),
                                  label: Text(isArabic ? 'تشغيل السورة كاملة' : 'Play Full Surah'),
                                ),
                                OutlinedButton(
                                  onPressed: () => showReciterSelectorBottomSheet(context, ref),
                                  child: Text(isArabic ? 'اختيار قارئ آخر' : 'Change Reciter'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ] else ...[
                      // Ayah playback primary action
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isThisAyahActive && audioState.repeatCount > 1) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    audioState.isWaitingRepeatDelay ? Icons.timer_outlined : Icons.repeat,
                                    size: 15,
                                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    audioState.isWaitingRepeatDelay
                                        ? (isArabic
                                            ? 'فاصل زمني قبل التكرار التالي (${audioState.repeatDelaySeconds} ث)...'
                                            : 'Waiting delay (${audioState.repeatDelaySeconds}s)...')
                                        : (isArabic
                                            ? 'التكرار: ${audioState.repeatCount - audioState.repeatTimesLeft + 1} من ${audioState.repeatCount}'
                                            : 'Repetition: ${audioState.repeatCount - audioState.repeatTimesLeft + 1} of ${audioState.repeatCount}'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                if (isCurrentPlaying) ...[
                                  FilledButton.icon(
                                    onPressed: () => audioCtrl.pause(),
                                    icon: const Icon(Icons.pause, size: 20),
                                    label: Text(isArabic ? 'إيقاف مؤقت' : 'Pause'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                                      foregroundColor: isDark ? Colors.black87 : Colors.white,
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => audioCtrl.stop(),
                                    icon: const Icon(Icons.stop, size: 20),
                                    label: Text(isArabic ? 'إيقاف' : 'Stop'),
                                  ),
                                ] else ...[
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: FilledButton.icon(
                                      onPressed: () => audioCtrl.playAyah(
                                        ayah.surahNumber,
                                        ayah.ayahNumberInSurah,
                                      ),
                                      icon: const Icon(Icons.play_circle_fill, size: 22),
                                      label: Text(
                                        isArabic ? 'تشغيل وترديد الآية' : 'Play & Repeat Ayah',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                        backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                                        foregroundColor: isDark ? Colors.black87 : Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    const SizedBox(height: 16),


                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

  void _showAudioLicensingNoticeDialog(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.policy_outlined, size: 36, color: AppColors.gold),
        title: Text(
          isArabic ? 'تلاوة السورة غير متوفرة لهذا القارئ' : 'Recitation Unavailable for this Reciter',
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic
                  ? 'تسجيلات القارئ الحالي تشمل مجموعة محددة من السور. للاستماع لكامل سور القرآن الكريم (114 سورة)، يمكنك اختيار أحد القراء الآخرين مثل الشيخ مشاري العفاسي، أو الشيخ عبد الباسط عبد الصمد، أو الشيخ المنشاوي، أو الشيخ السديس من قائمة القراء.'
                  : 'The currently selected reciter provides a partial collection of surahs. To listen to all 114 surahs of the Holy Quran, please switch to Mishari Alafasy, AbdulBaset, Minshawi, or Sudais from the reciter selector.',
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
            const SizedBox(height: 12),
            Text(
              isArabic
                  ? 'لا يضم التطبيق أي تسجيلات صوتية مقرصنة أو غير مرخصة.'
                  : 'NOOR never serves unverified or unauthorized audio recordings.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push('/provenance');
            },
            child: Text(isArabic ? 'سجل المصادر والتراخيص' : 'View Provenance Register'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isArabic ? 'فهمت ذلك' : 'Understood'),
          ),
        ],
      ),
    );
  }

  void _showFontSizeDialog() {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isArabic ? 'حجم الخط القرآني' : 'Quran Font Size'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                    style: AppTypography.quranVerse(context, fontSize: _fontSize),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Slider(
                    value: _fontSize,
                    min: 18.0,
                    max: 36.0,
                    divisions: 9,
                    label: '${_fontSize.round()} sp',
                    onChanged: (val) {
                      setDialogState(() => _fontSize = val);
                      setState(() => _fontSize = val);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(isArabic ? 'تم' : 'Done'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showTranslationEditionDialog(BuildContext context, bool isArabic) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.gold : AppColors.tealPrimary;
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(
            isArabic ? 'ترجمة معاني القرآن الكريم' : 'Quran Translation Edition',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.check_circle,
                  color: activeColor,
                ),
                title: Text(
                  isArabic ? 'ترجمة طلال عيتاني (The Clear Quran)' : 'Talal Itani (The Clear Quran)',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  isArabic
                      ? 'الترجمة المعتمدة والمرخصة رسمياً بموجب CC BY-ND 4.0 مع منحة تجارية صريحة من المؤلف (ClearQuran.com).'
                      : 'Verified translation licensed under CC BY-ND 4.0 with explicit commercial grant from author (ClearQuran.com).',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(
                    color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isArabic ? 'سياسة التراخيص الصارمة' : 'NOOR Licensing Policy',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isArabic
                          ? 'حفاظاً على الأمانة الشرعية وحقوق الملكية، لا يتيح تطبيق نور الرحمن اختيار أي ترجمة تاريخية (مثل ترجمة بيكثال 1930) إلا بعد اكتمال التدقيق القانوني المستقل والحصول على التراخيص الموثقة.'
                          : 'In adherence to legal and theological rigor, Noor Al-Rahman (NOOR) does not expose historical translations (such as Pickthall 1930) as selectable options until independent copyright clearance is completed.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                context.push('/provenance');
              },
              child: Text(isArabic ? 'سجل التراخيص' : 'Rights Register'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(isArabic ? 'حسناً' : 'Dismiss'),
            ),
          ],
        );
      },
    );
  }

  void _showAyahNoteModal(
    BuildContext context,
    Ayah ayah,
    bool isArabic,
    bool isDark,
  ) {
    final notes = ref.read(userNotesProvider);
    UserNote? existingNote;
    for (final n in notes) {
      if (n.surahNumber == ayah.surahNumber && n.ayahNumber == ayah.ayahNumberInSurah) {
        existingNote = n;
        break;
      }
    }

    final titleController = TextEditingController(
      text: existingNote?.title ??
          (isArabic
              ? 'تأمل: سورة ${_surahMetadata?.nameArabic ?? ""} (${ayah.ayahNumberInSurah})'
              : 'Reflection: Surah ${_surahMetadata?.nameTransliteration ?? ""} (${ayah.ayahNumberInSurah})'),
    );
    final contentController = TextEditingController(text: existingNote?.content ?? '');
    String selectedTag = existingNote?.tags.isNotEmpty == true
        ? existingNote!.tags.first
        : (isArabic ? 'تدبر' : 'Reflection');
    final availableTags = isArabic
        ? ['تدبر', 'دعاء', 'تفسير', 'عمل بالآية', 'حفظ']
        : ['Reflection', 'Dua', 'Tafsir', 'Action', 'Hifz'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isArabic ? 'الخواطر والتأملات الشخصية' : 'Personal Ayah Reflection',
                        style: AppTypography.cardTitle(context).copyWith(
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                      if (existingNote != null)
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                          tooltip: isArabic ? 'حذف الخاطرة' : 'Delete note',
                          onPressed: () async {
                            await ref.read(userNotesProvider.notifier).delete(existingNote!.id);
                            if (context.mounted) {
                              Navigator.pop(sheetCtx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isArabic ? 'تم حذف الخاطرة' : 'Note deleted'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isArabic
                        ? 'الآية ${ayah.ayahNumberInSurah} من سورة ${_surahMetadata?.nameArabic ?? ""}'
                        : 'Ayah ${ayah.ayahNumberInSurah} of Surah ${_surahMetadata?.nameTransliteration ?? ""}',
                    style: AppTypography.caption(context),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'عنوان الخاطرة' : 'Note Title',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: contentController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'نص الخاطرة / الفائدة' : 'Your reflection or notes',
                      hintText: isArabic
                          ? 'اكتب ما فتح الله به عليك من معانٍ أو خطط للعمل بالآية...'
                          : 'Write your thoughts, reflections, or action items...',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: availableTags.map((tag) {
                      final isSel = selectedTag == tag;
                      return ChoiceChip(
                        label: Text(tag, style: const TextStyle(fontSize: 12)),
                        selected: isSel,
                        onSelected: (val) {
                          if (val) {
                            setSheetState(() => selectedTag = tag);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () async {
                      final content = contentController.text.trim();
                      if (content.isEmpty) return;
                      final id = existingNote?.id ?? 'note_${DateTime.now().millisecondsSinceEpoch}';
                      final note = UserNote(
                        id: id,
                        title: titleController.text.trim().isEmpty
                            ? (isArabic ? 'خاطرة تدبر' : 'Reflection')
                            : titleController.text.trim(),
                        content: content,
                        surahNumber: ayah.surahNumber,
                        ayahNumber: ayah.ayahNumberInSurah,
                        tags: [selectedTag],
                        createdAt: existingNote?.createdAt ?? DateTime.now(),
                        updatedAt: DateTime.now(),
                      );
                      await ref.read(userNotesProvider.notifier).save(note);
                      if (context.mounted) {
                        Navigator.pop(sheetCtx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isArabic
                                  ? 'تم حفظ الخاطرة بنجاح'
                                  : 'Reflection saved successfully',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.check),
                    label: Text(isArabic ? 'حفظ الخاطرة' : 'Save Reflection'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPageJumpDialog(BuildContext context, bool isArabic) {
    final pageController = TextEditingController(
      text: _ayahs.isNotEmpty ? '${_ayahs.first.page}' : '1',
    );
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.auto_stories,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.gold
                    : AppColors.tealPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isArabic ? 'الانتقال إلى صفحة المصحف' : 'Jump to Quran Page',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isArabic
                      ? 'أدخل رقم الصفحة من 1 إلى 604 (مصحف المدينة المنورة):'
                      : 'Enter Madani page number (1 to 604):',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: pageController,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    labelText: isArabic ? 'رقم الصفحة' : 'Page Number',
                    border: const OutlineInputBorder(),
                    hintText: '1 - 604',
                  ),
                  validator: (val) {
                    final p = int.tryParse(val?.trim() ?? '');
                    if (p == null || p < 1 || p > 604) {
                      return isArabic
                          ? 'الرجاء إدخال رقم بين 1 و 604'
                          : 'Enter a number between 1 and 604';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final targetPage = int.parse(pageController.text.trim());
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(ctx);
                  final firstAyah =
                      await ref.read(quranRepositoryProvider).getFirstAyahOfPage(targetPage);
                  if (firstAyah != null && mounted) {
                    await _loadSurah(
                      firstAyah.surahNumber,
                      targetAyahNumber: firstAyah.ayahNumberInSurah,
                    );
                    if (!mounted) return;
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic
                              ? 'تم الانتقال إلى الصفحة $targetPage (سورة ${firstAyah.surahNumber}، الآية ${firstAyah.ayahNumberInSurah})'
                              : 'Jumped to page $targetPage (Surah ${firstAyah.surahNumber}, Ayah ${firstAyah.ayahNumberInSurah})',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                }
              },
              child: Text(isArabic ? 'انتقال' : 'Jump'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMemorizationControlsBar(bool isArabic, bool isDark) {
    final hiddenCount = _ayahs.length - _revealedAyahs.length;
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
    final audioState = ref.watch(quranAudioControllerProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.12),
        border: Border(
          bottom: BorderSide(
            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.28),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.school,
                    size: 18,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isArabic
                        ? 'المحفوظ: $hiddenCount / ${_ayahs.length} مخفي'
                        : 'Hidden: $hiddenCount / ${_ayahs.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: const Size(0, 28),
                    ),
                    onPressed: () {
                      setState(() {
                        _revealedAyahs.addAll(_ayahs.map((a) => a.ayahNumberInSurah));
                      });
                    },
                    icon: const Icon(Icons.visibility, size: 14),
                    label: Text(
                      isArabic ? 'كشف الكل' : 'Reveal all',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: const Size(0, 28),
                    ),
                    onPressed: () {
                      setState(() {
                        _revealedAyahs.clear();
                      });
                    },
                    icon: const Icon(Icons.visibility_off, size: 14),
                    label: Text(
                      isArabic ? 'إخفاء الكل' : 'Hide all',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                isArabic ? 'تكرار التلاوة للتثبيت: ' : 'Repeat practice: ',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              ...[1, 3, 5, 10].map((c) {
                final isSel = audioState.repeatCount == c;
                return ChoiceChip(
                  label: Text('${c}x', style: const TextStyle(fontSize: 10)),
                  selected: isSel,
                  onSelected: (_) => audioCtrl.setRepeatCount(c),
                  visualDensity: VisualDensity.compact,
                );
              }),
              if (![1, 3, 5, 10].contains(audioState.repeatCount))
                ChoiceChip(
                  label: Text('${audioState.repeatCount}x', style: const TextStyle(fontSize: 10)),
                  selected: true,
                  onSelected: (_) => _showCustomRepeatDialog(context, ref),
                  visualDensity: VisualDensity.compact,
                ),
              ActionChip(
                label: Text(isArabic ? 'مخصص' : 'Custom', style: const TextStyle(fontSize: 10)),
                onPressed: () => _showCustomRepeatDialog(context, ref),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAyahNoteSnippet({
    required UserNote note,
    required bool isDark,
    required bool isArabic,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.edit_note,
              size: 16,
              color: isDark ? AppColors.gold : AppColors.tealPrimary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                  Text(
                    note.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showTranslation = _resolvedShowTranslation(isArabic);

    final surahTitle = _surahMetadata != null
        ? (isArabic
            ? 'سُورَةُ ${_surahMetadata!.nameArabic}'
            : 'Surah ${_surahMetadata!.nameTransliteration}')
        : '${l10n.surahLabel} $_currentSurahNumber';

    final visibleAyah = _ayahs.isNotEmpty
        ? _ayahs[_currentVisibleAyahIndex.clamp(0, _ayahs.length - 1)]
        : null;
    final topSubhead = visibleAyah != null
        ? (isArabic
            ? 'الجزء ${visibleAyah.juz} • الصفحة ${visibleAyah.page}'
            : '${l10n.juzLabel} ${visibleAyah.juz} • ${l10n.pageLabel} ${visibleAyah.page}')
        : '';

    return Scaffold(
      appBar: _isFocusedMode
          ? null
          : AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              surahTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            if (topSubhead.isNotEmpty)
              Text(
                topSubhead,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.gold : AppColors.goldMuted,
                  fontWeight: FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
          ],
        ),
        actions: [
          // Reading Presentation Mode Toggle: Continuous Mushaf Mode <-> Ayah-by-Ayah Mode
          IconButton(
            key: const Key('button_toggle_reading_mode'),
            icon: Icon(
              _readingMode == QuranReadingMode.mushaf
                  ? Icons.view_agenda_outlined
                  : Icons.auto_stories_outlined,
              size: 20,
              color: AppColors.gold,
            ),
            tooltip: _readingMode == QuranReadingMode.mushaf
                ? (isArabic ? 'التبديل إلى وضع آية بآية' : 'Switch to Ayah-by-Ayah Mode')
                : (isArabic ? 'التبديل إلى وضع المصحف المتصل' : 'Switch to Continuous Mushaf Mode'),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            onPressed: _toggleReadingMode,
          ),
          // Search in Quran
          IconButton(
            icon: const Icon(Icons.search, size: 20),
            tooltip: isArabic ? 'البحث في القرآن والترجمة' : 'Search Quran & Translation',
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            onPressed: () => _showSearchDialog(context, isArabic),
          ),
          // Memorization Mode (Hifz) Toggle
          IconButton(
            icon: Icon(
              _memorizationMode ? Icons.school : Icons.school_outlined,
              color: _memorizationMode ? AppColors.gold : null,
              size: 20,
            ),
            tooltip: isArabic ? 'وضع الحفظ والتسميع' : 'Memorization Mode',
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            onPressed: () {
              setState(() {
                _memorizationMode = !_memorizationMode;
                _revealedAyahs.clear();
              });
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _memorizationMode
                        ? (isArabic
                            ? 'تم تفعيل وضع الحفظ والتسميع — انقر على أي آية للكشف عنها'
                            : 'Memorization mode enabled — tap any ayah to reveal')
                        : (isArabic
                            ? 'تم إيقاف وضع الحفظ والتسميع'
                            : 'Memorization mode disabled'),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          // Focused Reading Mode
          IconButton(
            icon: const Icon(Icons.fullscreen, size: 20),
            tooltip: isArabic ? 'وضع القراءة المركّزة' : 'Focused Reading Mode',
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            onPressed: () {
              setState(() {
                _isFocusedMode = true;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isArabic
                        ? 'تم تفعيل وضع القراءة المركزة'
                        : 'Focused reading mode enabled',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          // More options overflow menu
          PopupMenuButton<String>(
            tooltip: isArabic ? 'خيارات إضافية' : 'More Options',
            icon: const Icon(Icons.more_vert, size: 20),
            padding: EdgeInsets.zero,
            onSelected: (action) {
              switch (action) {
                case 'font_size':
                  _showFontSizeDialog();
                  break;
                case 'page_jump':
                  _showPageJumpDialog(context, isArabic);
                  break;
                case 'reciter':
                  showReciterSelectorBottomSheet(context, ref);
                  break;
                case 'downloads':
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const RecitersDownloadsScreen(),
                    ),
                  );
                  break;
                case 'transliteration':
                  setState(() {
                    _showTransliteration = !_showTransliteration;
                  });
                  break;
                case 'translation':
                  setState(() {
                    _showTranslationOverride = !showTranslation;
                  });
                  break;
                case 'arabic':
                  setState(() {
                    _showArabicInEnglishMode = !_showArabicInEnglishMode;
                  });
                  break;
                case 'translation_edition':
                  _showTranslationEditionDialog(context, isArabic);
                  break;
              }
            },
            itemBuilder: (menuCtx) => [
              PopupMenuItem<String>(
                value: 'font_size',
                child: Row(
                  children: [
                    Icon(
                      Icons.format_size,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic ? 'تعديل حجم الخط' : 'Change Font Size',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'page_jump',
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_stories_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic ? 'الانتقال لرقم الصفحة' : 'Jump to Page',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'reciter',
                child: Row(
                  children: [
                    Icon(
                      Icons.record_voice_over_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic ? 'اختيار القارئ' : 'Select Reciter',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'downloads',
                child: Row(
                  children: [
                    Icon(
                      Icons.download_for_offline_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic ? 'القرّاء والتنزيلات' : 'Reciters & Downloads',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'transliteration',
                child: Row(
                  children: [
                    Icon(
                      _showTransliteration ? Icons.record_voice_over : Icons.record_voice_over_outlined,
                      size: 20,
                      color: _showTransliteration
                          ? AppColors.gold
                          : (isDark ? AppColors.gold : AppColors.tealPrimary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic
                            ? (_showTransliteration ? 'إخفاء النطق الصوتي' : 'نطق الآيات باللاتينية')
                            : (_showTransliteration ? 'Hide Transliteration' : 'Show Transliteration'),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'translation',
                child: Row(
                  children: [
                    Icon(
                      showTranslation ? Icons.translate : Icons.translate_outlined,
                      size: 20,
                      color: showTranslation
                          ? AppColors.gold
                          : (isDark ? AppColors.gold : AppColors.tealPrimary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic
                            ? (showTranslation
                                ? 'إخفاء ترجمة المعنى (طلال عيتاني)'
                                : 'ترجمة المعاني (طلال عيتاني - ClearQuran)')
                            : (showTranslation
                                ? 'Hide Translation (ClearQuran)'
                                : 'Show Translation (ClearQuran)'),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'translation_edition',
                child: Row(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isArabic ? 'اختيار ترجمة المعنى...' : 'Select Translation Edition...',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isArabic)
                PopupMenuItem<String>(
                  value: 'arabic',
                  child: Row(
                    children: [
                      Icon(
                        _showArabicInEnglishMode ? Icons.auto_stories : Icons.auto_stories_outlined,
                        size: 20,
                        color: _showArabicInEnglishMode
                            ? AppColors.gold
                            : (isDark ? AppColors.gold : AppColors.tealPrimary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _showArabicInEnglishMode ? 'Hide Arabic Text' : 'Show Arabic Text',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: AppSpacing.screenPadding,
                        child: Text(_errorMessage!, textAlign: TextAlign.center),
                      ),
                    )
                  : Column(
                      children: [
                        if (_memorizationMode)
                          _buildMemorizationControlsBar(isArabic, isDark),
                        Expanded(
                          child: _buildReaderBody(context, isArabic, isDark, showTranslation),
                        ),
                      ],
                    ),
          if (_isFocusedMode)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              right: isArabic ? null : 16,
              left: isArabic ? 16 : null,
              child: SafeArea(
                child: Material(
                  color: (isDark ? AppColors.darkSurface : Colors.white).withValues(alpha: 0.85),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.4),
                    ),
                  ),
                  elevation: 4,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => _isFocusedMode = false),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.fullscreen_exit,
                            size: 18,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isArabic ? 'إنهاء التكبير' : 'Exit Focus',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomSheet: _isFocusedMode
          ? null
          : QuranAudioPlayerBar(
              surahNumber: _currentSurahNumber,
              surahName: surahTitle,
            ),
      bottomNavigationBar: _isFocusedMode
          ? null
          : Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceSubtle : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$_currentSurahNumber:${visibleAyah?.ayahNumberInSurah ?? 1}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
            Consumer(
              builder: (context, ref, _) {
                final currentReciterId = ref.watch(quranAudioControllerProvider.select((s) => s.reciterId));
                final isAvailable = currentReciterId == AnasAdamCatalog.reciterId
                    ? AnasAdamCatalog.isSurahAvailable(_currentSurahNumber)
                    : true;
                final (isHeaderPlaying, isPanelVisible) = ref.watch(
                  quranAudioControllerProvider.select(
                    (s) => (s.isPlaying && s.currentSurahNumber == _currentSurahNumber, s.isPanelVisible),
                  ),
                );
                final audioCtrl = ref.read(quranAudioControllerProvider.notifier);

                if (!isAvailable) {
                  return AccessibleTapTarget(
                    semanticLabel: isArabic
                        ? 'تلاوة هذه السورة غير متوفرة لهذا القارئ'
                        : 'Recitation not available for this reciter',
                    onTap: () => _showAudioLicensingNoticeDialog(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Icon(
                        Icons.volume_off_rounded,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        size: 20,
                      ),
                    ),
                  );
                }

                return AccessibleTapTarget(
                  semanticLabel: isArabic ? 'مشغل التلاوة المرخصة' : 'Licensed Recitation Player',
                  onTap: () {
                    if (isPanelVisible) {
                      if (isHeaderPlaying) {
                        audioCtrl.pause();
                      } else {
                        audioCtrl.resume();
                      }
                    } else {
                      if (ref.read(quranAudioControllerProvider).reciterId == AnasAdamCatalog.reciterId) {
                        audioCtrl.playFullSurah(_currentSurahNumber);
                      } else {
                        audioCtrl.playAyah(_currentSurahNumber, 1);
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.8),
                      ),
                    ),
                    child: Icon(
                      isHeaderPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      size: 20,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.format_size, size: 20),
              tooltip: isArabic ? 'حجم الخط' : 'Font Size',
              onPressed: _showFontSizeDialog,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaskedAyahPlaceholder({
    required Ayah ayah,
    required bool isDark,
    required bool isArabic,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _revealedAyahs.add(ayah.ayahNumberInSurah);
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.visibility_off_outlined,
                  size: 18,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  isArabic
                      ? 'الآية ${ayah.ayahNumberInSurah} مخفية للتسميع — انقر للكشف'
                      : 'Ayah ${ayah.ayahNumberInSurah} hidden — tap to reveal',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                ),
              ],
            ),
            AyahRosette(
              ayahNumber: ayah.ayahNumberInSurah,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRehideAyahButton({
    required int ayahNumber,
    required bool isDark,
    required bool isArabic,
  }) {
    return Align(
      alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          minimumSize: const Size(0, 24),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () {
          setState(() {
            _revealedAyahs.remove(ayahNumber);
          });
        },
        icon: Icon(
          Icons.visibility_off,
          size: 14,
          color: isDark ? AppColors.gold : AppColors.tealPrimary,
        ),
        label: Text(
          isArabic ? 'إعادة الإخفاء' : 'Hide again',
          style: TextStyle(
            fontSize: 11,
            color: isDark ? AppColors.gold : AppColors.tealPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildReaderBody(
    BuildContext context,
    bool isArabic,
    bool isDark,
    bool showTranslation,
  ) {
    final bookmarks = ref.watch(bookmarksProvider);
    final bookmarkedContentIds =
        bookmarks.map((b) => b.contentId).toSet();
    final (isAudioPlaying, audioPlayingSurah, audioPlayingAyah) = ref.watch(
      quranAudioControllerProvider.select(
        (s) => (s.isPlaying, s.currentSurahNumber, s.currentAyahNumber),
      ),
    );
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
    final userNotes = ref.watch(userNotesProvider);
    final notesByAyah = <int, UserNote>{};
    for (final n in userNotes) {
      if (n.surahNumber == _currentSurahNumber && n.ayahNumber != null) {
        notesByAyah[n.ayahNumber!] = n;
      }
    }

    // Separate Optional Continuous Mushaf-Style Page Layout Mode
    if (_readingMode == QuranReadingMode.mushaf && !_memorizationMode) {
      return MushafContinuousView(
        surah: _surahMetadata ??
            db.Surah(
              number: _currentSurahNumber,
              nameArabic: '',
              nameTransliteration: '',
              nameEnglish: '',
              ayahCount: _ayahs.length,
              revelationPlace: 'meccan',
            ),
        ayahs: _ayahs,
        selectedAyahNumber: (audioPlayingSurah == _currentSurahNumber ? audioPlayingAyah : null) ?? _selectedAyahNumber,
        onAyahSelected: (ayah) {
          setState(() => _selectedAyahNumber = ayah.ayahNumberInSurah);
          _showAyahActions(ayah, context);
        },
        fontSize: _fontSize,
        isArabic: isArabic,
        isDark: isDark,
        bookmarkedAyahIds: bookmarkedContentIds,
        getDisplayArabicText: _getDisplayArabicText,
        translations: _translations,
        showTranslation: showTranslation,
        scrollController: _scrollController,
      );
    }

    // Canonical Basmala rules:
    // Surah 1: Basmala IS Verse 1. Header does not show separate Basmala banner.
    // Surah 9 (At-Tawbah): NO Basmala anywhere.
    // Surahs 2..114: Header displays decorative Basmala banner.
    final showBismillahHeader = _currentSurahNumber != 1 && _currentSurahNumber != 9;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _ayahs.length + 2, // Header (0) + verses (1..N) + Footer (N+1)
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildSurahHeader(context, showBismillahHeader);
        }

        // Bottom Surah Navigation Footer
        if (index == _ayahs.length + 1) {
          return _buildSurahNavigationFooter(context, isArabic, isDark);
        }

        final ayah = _ayahs[index - 1];
        final isBookmarked = bookmarkedContentIds.contains(ayah.contentId);
        final previousAyah = index > 1 ? _ayahs[index - 2] : null;

        final isAyahPlaying = isAudioPlaying &&
            audioPlayingSurah == _currentSurahNumber &&
            audioPlayingAyah == ayah.ayahNumberInSurah;

        // Check if page boundary was crossed
        final bool isPageBoundary = previousAyah != null && ayah.page != previousAyah.page;
        final displayText = _getDisplayArabicText(ayah);
        final translation = _translations[ayah.ayahNumberInSurah];
        final transliteration = _transliterations[ayah.ayahNumberInSurah];
        final isMasked = _memorizationMode && !_revealedAyahs.contains(ayah.ayahNumberInSurah);
        final noteForAyah = notesByAyah[ayah.ayahNumberInSurah];

        return Column(
          key: _ayahKeys.putIfAbsent(ayah.ayahNumberInSurah, () => GlobalKey()),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isPageBoundary)
              PageBoundaryDivider(
                pageNumber: ayah.page,
                juzNumber: ayah.juz,
              ),
            InkWell(
              onTap: () => _showAyahActions(ayah, context),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: isAyahPlaying
                      ? Border.all(color: AppColors.gold, width: 2.0)
                      : (isBookmarked ? Border.all(color: AppColors.gold, width: 1.5) : null),
                  color: isAyahPlaying
                      ? (isDark
                          ? AppColors.gold.withValues(alpha: 0.18)
                          : AppColors.gold.withValues(alpha: 0.12))
                      : (isBookmarked
                          ? (isDark
                              ? AppColors.gold.withValues(alpha: 0.12)
                              : AppColors.gold.withValues(alpha: 0.08))
                          : (isDark
                              ? AppColors.darkSurface.withValues(alpha: 0.5)
                              : AppColors.lightSurfaceSubtle.withValues(alpha: 0.4))),
                ),
                child: isArabic
                    // ------------------ ARABIC MODE ------------------
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isMasked)
                            _buildMaskedAyahPlaceholder(
                              ayah: ayah,
                              isDark: isDark,
                              isArabic: true,
                            )
                          else ...[
                            // Arabic Quran Verse with proper right alignment & Rosette
                            Text.rich(
                            TextSpan(
                              style: AppTypography.quranVerse(context, fontSize: _fontSize).copyWith(
                                fontFamily: 'AmiriQuran',
                                height: 2.2,
                              ),
                              children: [
                                TextSpan(text: displayText),
                                const TextSpan(text: ' '),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (isBookmarked) ...[
                                          const Icon(
                                            Icons.bookmark,
                                            color: AppColors.gold,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 4),
                                        ],
                                        AccessibleTapTarget(
                                          semanticLabel: isAyahPlaying
                                              ? (isArabic ? 'إيقاف تلاوة الآية ${ayah.ayahNumberInSurah}' : 'Pause Ayah ${ayah.ayahNumberInSurah}')
                                              : (isArabic ? 'استماع للآية ${ayah.ayahNumberInSurah}' : 'Play Ayah ${ayah.ayahNumberInSurah}'),
                                          onTap: () {
                                            audioCtrl.togglePlayPauseAyah(
                                              _currentSurahNumber,
                                              ayah.ayahNumberInSurah,
                                              maxAyahsInSurah: _ayahs.length,
                                            );
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(horizontal: 4),
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isAyahPlaying
                                                  ? AppColors.gold
                                                  : (isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.06)),
                                            ),
                                            child: Icon(
                                              isAyahPlaying ? Icons.pause : Icons.play_arrow,
                                              size: 16,
                                              color: isAyahPlaying
                                                  ? AppColors.tealPrimary
                                                  : (isDark ? AppColors.gold : AppColors.tealPrimary),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        AyahRosette(
                                          ayahNumber: ayah.ayahNumberInSurah,
                                          size: 26,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                          ),
                          if (_memorizationMode)
                            _buildRehideAyahButton(
                              ayahNumber: ayah.ayahNumberInSurah,
                              isDark: isDark,
                              isArabic: true,
                            ),
                        ],

                          // Distinct Pronunciation / Transliteration in Arabic mode
                          if (_showTransliteration && transliteration != null && transliteration.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.18),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    margin: const EdgeInsets.only(right: 8, top: 2),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.gold.withValues(alpha: 0.2)
                                          : AppColors.tealPrimary.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'نطق',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      transliteration,
                                      style: TextStyle(
                                        fontStyle: FontStyle.italic,
                                        fontSize: (_fontSize * 0.55).clamp(12.0, 17.0),
                                        height: 1.45,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                      textDirection: TextDirection.ltr,
                                      textAlign: TextAlign.left,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Optional Translation in Arabic mode
                          if (showTranslation && translation != null && translation.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              translation,
                              style: AppTypography.translation(context).copyWith(
                                fontSize: (_fontSize * 0.58).clamp(12.0, 18.0),
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.left,
                            ),
                          ],
                          if (noteForAyah != null)
                            _buildAyahNoteSnippet(
                              note: noteForAyah,
                              isDark: isDark,
                              isArabic: true,
                              onTap: () => _showAyahNoteModal(context, ayah, true, isDark),
                            ),
                        ],
                      )
                    // ------------------ ENGLISH MODE ------------------
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Arabic Uthmani Quran verse in English mode
                          if (_showArabicInEnglishMode || !showTranslation) ...[
                            if (isMasked)
                              _buildMaskedAyahPlaceholder(
                                ayah: ayah,
                                isDark: isDark,
                                isArabic: false,
                              )
                            else ...[
                              Text.rich(
                                TextSpan(
                                  style: AppTypography.quranVerse(context, fontSize: _fontSize * 0.92).copyWith(
                                    fontFamily: 'AmiriQuran',
                                    height: 2.2,
                                  ),
                                  children: [
                                    TextSpan(text: displayText),
                                    const TextSpan(text: ' '),
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (isBookmarked) ...[
                                              const Icon(
                                                Icons.bookmark,
                                                color: AppColors.gold,
                                                size: 20,
                                              ),
                                              const SizedBox(width: 4),
                                            ],
                                            AccessibleTapTarget(
                                              semanticLabel: isAyahPlaying
                                                  ? 'Pause Ayah ${ayah.ayahNumberInSurah}'
                                                  : 'Play Ayah ${ayah.ayahNumberInSurah}',
                                              onTap: () {
                                                audioCtrl.togglePlayPauseAyah(
                                                  _currentSurahNumber,
                                                  ayah.ayahNumberInSurah,
                                                  maxAyahsInSurah: _ayahs.length,
                                                );
                                              },
                                              child: Container(
                                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                                padding: const EdgeInsets.all(4),
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: isAyahPlaying
                                                      ? AppColors.gold
                                                      : (isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.06)),
                                                ),
                                                child: Icon(
                                                  isAyahPlaying ? Icons.pause : Icons.play_arrow,
                                                  size: 15,
                                                  color: isAyahPlaying
                                                      ? AppColors.tealPrimary
                                                      : (isDark ? AppColors.gold : AppColors.tealPrimary),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            AyahRosette(
                                              ayahNumber: ayah.ayahNumberInSurah,
                                              size: 24,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.right,
                                textDirection: TextDirection.rtl,
                              ),
                              if (_memorizationMode)
                                _buildRehideAyahButton(
                                  ayahNumber: ayah.ayahNumberInSurah,
                                  isDark: isDark,
                                  isArabic: false,
                                ),
                            ],
                          ],

                          // 2. Transliteration in English mode (Phonetic pronunciation)
                          if (_showTransliteration && transliteration != null && transliteration.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.18),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    margin: const EdgeInsets.only(right: 8, top: 2),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.gold.withValues(alpha: 0.2)
                                          : AppColors.tealPrimary.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Phonetic',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      transliteration,
                                      style: TextStyle(
                                        fontStyle: FontStyle.italic,
                                        fontSize: (_fontSize * 0.58).clamp(13.0, 18.0),
                                        height: 1.45,
                                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                      ),
                                      textDirection: TextDirection.ltr,
                                      textAlign: TextAlign.left,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // 3. English Translation (The Clear Quran - Talal Itani)
                          if (showTranslation && translation != null && translation.isNotEmpty) ...[
                            if (_showArabicInEnglishMode || _showTransliteration) const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  margin: const EdgeInsets.only(top: 2, right: 10),
                                  decoration: BoxDecoration(
                                    color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isBookmarked && !_showArabicInEnglishMode) ...[
                                        const Icon(Icons.bookmark, color: AppColors.gold, size: 14),
                                        const SizedBox(width: 3),
                                      ],
                                      AccessibleTapTarget(
                                        semanticLabel: isAyahPlaying
                                            ? 'Pause Ayah ${ayah.ayahNumberInSurah}'
                                            : 'Play Ayah ${ayah.ayahNumberInSurah}',
                                        onTap: () {
                                          audioCtrl.togglePlayPauseAyah(
                                            _currentSurahNumber,
                                            ayah.ayahNumberInSurah,
                                            maxAyahsInSurah: _ayahs.length,
                                          );
                                        },
                                        child: Icon(
                                          isAyahPlaying ? Icons.pause : Icons.play_arrow,
                                          size: 14,
                                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${ayah.ayahNumberInSurah}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    translation,
                                    style: AppTypography.translation(context).copyWith(
                                      fontSize: (_fontSize * 0.65).clamp(13.0, 20.0),
                                      fontWeight: FontWeight.w500,
                                      height: 1.5,
                                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                    ),
                                    textDirection: TextDirection.ltr,
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (noteForAyah != null)
                            _buildAyahNoteSnippet(
                              note: noteForAyah,
                              isDark: isDark,
                              isArabic: false,
                              onTap: () => _showAyahNoteModal(context, ayah, false, isDark),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSurahHeader(BuildContext context, bool showBismillah) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final metadata = _surahMetadata;
    if (metadata == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        children: [
          // Surah Title Frame
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark
                    ? AppColors.gold.withValues(alpha: 0.4)
                    : AppColors.tealPrimary.withValues(alpha: 0.3),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            ),
            child: Column(
              children: [
                Text(
                  'سُورَةُ ${metadata.nameArabic}',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                if (!isArabic) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Surah ${metadata.nameTransliteration}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  isArabic
                      ? '${metadata.ayahCount} آية • ${metadata.revelationPlace == "meccan" ? "مكية" : "مدنية"}'
                      : '${metadata.nameEnglish} • ${metadata.ayahCount} Verses • ${metadata.revelationPlace.toUpperCase()}',
                  style: AppTypography.caption(context).copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Central Basmala Banner for Surahs 2..114 (except 9)
          if (showBismillah) ...[
            const SizedBox(height: 14),
            const Text(
              _basmalaUthmani,
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 22,
                height: 1.8,
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
            if (!isArabic) ...[
              const SizedBox(height: 4),
              Text(
                'Bismi Allahi alrrahmani alrraheemi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontStyle: FontStyle.italic,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 8),
          ],
          // View Mode Selector Chips (Arabic | Translation | Transliteration)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                // Arabic Chip (toggles Arabic in English mode; always active indicator in Arabic mode)
                FilterChip(
                  key: const Key('chip_arabic'),
                  label: Text(
                    isArabic ? 'النص القرآني' : 'Arabic',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: (isArabic || _showArabicInEnglishMode)
                          ? (isDark ? Colors.black : Colors.white)
                          : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ),
                  selected: isArabic || _showArabicInEnglishMode,
                  selectedColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                  checkmarkColor: isDark ? Colors.black : Colors.white,
                  showCheckmark: true,
                  onSelected: isArabic
                      ? null
                      : (val) {
                          setState(() {
                            _showArabicInEnglishMode = val;
                          });
                        },
                ),
                // Translation Chip
                GestureDetector(
                  onLongPress: () => _showTranslationEditionDialog(context, isArabic),
                  child: FilterChip(
                    key: const Key('chip_translation'),
                    label: Text(
                      isArabic
                          ? 'ترجمة المعنى (طلال عيتاني)'
                          : 'Translation (ClearQuran)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _resolvedShowTranslation(isArabic)
                            ? (isDark ? Colors.black : Colors.white)
                            : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                    ),
                    selected: _resolvedShowTranslation(isArabic),
                    selectedColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                    checkmarkColor: isDark ? Colors.black : Colors.white,
                    showCheckmark: true,
                    onSelected: (val) {
                      setState(() {
                        _showTranslationOverride = val;
                      });
                    },
                  ),
                ),
                // Transliteration / Phonetics Chip
                FilterChip(
                  key: const Key('chip_transliteration'),
                  label: Text(
                    isArabic ? 'النطق الصوتي' : 'Transliteration',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _showTransliteration
                          ? (isDark ? Colors.black : Colors.white)
                          : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                  ),
                  selected: _showTransliteration,
                  selectedColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                  checkmarkColor: isDark ? Colors.black : Colors.white,
                  showCheckmark: true,
                  onSelected: (val) async {
                    setState(() {
                      _showTransliteration = val;
                    });
                    if (val && _transliterations.isEmpty) {
                      final repo = ref.read(quranRepositoryProvider);
                      final translitList = await repo.getTransliterationsForSurah(_currentSurahNumber);
                      final translitMap = <int, String>{};
                      for (final t in translitList) {
                        final parts = t.contentId.split(':');
                        if (parts.length >= 3) {
                          final aNum = int.tryParse(parts[2]);
                          if (aNum != null) {
                            translitMap[aNum] = t.text;
                          }
                        }
                      }
                      if (mounted) {
                        setState(() {
                          _transliterations = translitMap;
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 20),
        ],
      ),
    );
  }

  Widget _buildSurahNavigationFooter(BuildContext context, bool isArabic, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Surah Button
          if (_prevSurahMetadata != null)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _loadSurah(_currentSurahNumber - 1, targetAyahNumber: 1),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                icon: Icon(
                  isArabic ? Icons.arrow_forward : Icons.arrow_back,
                  size: 16,
                ),
                label: Text(
                  isArabic
                      ? 'السابقة: ${_prevSurahMetadata!.nameArabic}'
                      : 'Prev: ${_prevSurahMetadata!.nameTransliteration}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
          else
            const Spacer(),

          const SizedBox(width: 12),

          // Next Surah Button
          if (_nextSurahMetadata != null)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _loadSurah(_currentSurahNumber + 1, targetAyahNumber: 1),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tealPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                icon: Icon(
                  isArabic ? Icons.arrow_back : Icons.arrow_forward,
                  size: 16,
                ),
                label: Text(
                  isArabic
                      ? 'التالية: ${_nextSurahMetadata!.nameArabic}'
                      : 'Next: ${_nextSurahMetadata!.nameTransliteration}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
          else
            const Spacer(),
        ],
      ),
    );
  }

  void _showSearchDialog(BuildContext context, bool isArabic) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (modalCtx) {
        return _QuranSearchModal(
          isArabic: isArabic,
          isDark: isDark,
          onAyahSelected: (surahNumber, ayahNumber) {
            Navigator.pop(modalCtx);
            _loadSurah(surahNumber, targetAyahNumber: ayahNumber);
          },
        );
      },
    );
  }
}

class _QuranSearchModal extends ConsumerStatefulWidget {
  const _QuranSearchModal({
    required this.isArabic,
    required this.isDark,
    required this.onAyahSelected,
  });

  final bool isArabic;
  final bool isDark;
  final void Function(int surahNumber, int ayahNumber) onAyahSelected;

  @override
  ConsumerState<_QuranSearchModal> createState() => _QuranSearchModalState();
}

class _QuranSearchModalState extends ConsumerState<_QuranSearchModal> {
  final TextEditingController _controller = TextEditingController();
  List<QuranSearchResult> _results = [];
  bool _isSearching = false;
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 250), () async {
      setState(() => _isSearching = true);
      try {
        final service = ref.read(quranSearchServiceProvider);
        final hits = await service.search(query);
        if (mounted) {
          setState(() {
            _results = hits;
            _isSearching = false;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() => _isSearching = false);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: mediaQuery.size.height * 0.75,
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: widget.isDark ? AppColors.darkDivider : AppColors.lightDivider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _onQueryChanged,
                decoration: InputDecoration(
                  hintText: widget.isArabic
                      ? 'ابحث بالكلمة أو الآية أو الترجمة...'
                      : 'Search by Arabic word, verse or English...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _controller.clear();
                            _onQueryChanged('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: widget.isDark
                      ? AppColors.darkSurfaceSubtle
                      : AppColors.lightSurfaceSubtle,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_isSearching)
              const LinearProgressIndicator(minHeight: 2)
            else
              const SizedBox(height: 2),
            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Text(
                        _controller.text.trim().isEmpty
                            ? (widget.isArabic
                                ? 'اكتب كلمة للبحث في المصحف الشريف والترجمة'
                                : 'Type a word to search Quranic text & translation')
                            : (widget.isArabic
                                ? 'لم يتم العثور على نتائج تطابق "${_controller.text}"'
                                : 'No matching verses found for "${_controller.text}"'),
                        style: AppTypography.bodySmall(context),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: _results.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final hit = _results[index];
                        return InkWell(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          onTap: () => widget.onAyahSelected(
                            hit.surahNumber,
                            hit.ayahNumber,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: widget.isDark
                                  ? AppColors.darkSurfaceSubtle
                                  : AppColors.lightSurfaceSubtle,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                              border: Border.all(
                                color: widget.isDark
                                    ? AppColors.darkDivider
                                    : AppColors.lightDivider,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      widget.isArabic
                                          ? 'سورة ${hit.surahNameArabic} • الآية ${hit.ayahNumber}'
                                          : '${hit.surahNameEnglish} • Ayah ${hit.ayahNumber}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: widget.isDark
                                            ? AppColors.gold
                                            : AppColors.tealPrimary,
                                      ),
                                    ),
                                    Text(
                                      hit.reference,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  hit.arabicText,
                                  style: const TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 18,
                                    height: 1.6,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                                if (hit.translationText != null &&
                                    hit.translationText!.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    hit.translationText!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: widget.isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                      fontStyle: FontStyle.italic,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
