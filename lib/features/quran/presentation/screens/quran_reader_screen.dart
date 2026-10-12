import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/theme/app_colors.dart';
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

/// The accessible Verse-Flow Qur'an reader screen.
///
/// Features:
/// 1. True Uthmani script typography rendered via bundled Amiri Quran font
/// 2. Natural RTL right-aligned text flow (eliminated distorted `TextAlign.justify`)
/// 3. Canonical single-Basmala presentation (stripped duplicate from Ayah 1 of Surahs 2-114)
/// 4. Offline English translation layer (Saheeh International) toggleable per user preference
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
  bool _showTransliteration = false;
  bool _showArabicInEnglishMode = true;
  double _fontSize = 24.0;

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
    _loadSurah(_currentSurahNumber, targetAyahNumber: _targetAyahNumber);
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
    });

    try {
      final repo = ref.read(quranRepositoryProvider);
      final ayahs = await repo.getSurah(surahNumber);
      final metadata = await repo.getSurahMetadata(surahNumber);

      db.Surah? prev;
      db.Surah? next;
      if (surahNumber > 1) {
        prev = await repo.getSurahMetadata(surahNumber - 1);
      }
      if (surahNumber < 114) {
        next = await repo.getSurahMetadata(surahNumber + 1);
      }

      // Load translations for this surah
      final transList = await repo.getTranslationsForSurah(surahNumber, 'en');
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

      // Load transliterations for this surah
      final translitList = await repo.getTransliterationsForSurah(surahNumber);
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

      // Save last read position in SQLite and notify listeners
      await ref.read(lastReadAyahProvider.notifier).saveLastRead(
        surahNumber: surahNumber,
        ayahNumber: targetAyahNumber,
      );

      if (mounted) {
        setState(() {
          _currentSurahNumber = surahNumber;
          _ayahs = ayahs;
          _translations = transMap;
          _transliterations = translitMap;
          _surahMetadata = metadata;
          _prevSurahMetadata = prev;
          _nextSurahMetadata = next;
          _isLoading = false;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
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
    if (_currentSurahNumber != 1 &&
        _currentSurahNumber != 9 &&
        ayah.ayahNumberInSurah == 1) {
      final raw = ayah.arabicText.trim();
      // Match with or without diacritics
      if (raw.startsWith(_basmalaUthmani)) {
        return raw.substring(_basmalaUthmani.length).trim();
      }
      // Tanzil text format check:
      if (raw.length > 38 && raw.contains('ٱلرَّحِيمِ')) {
        final idx = raw.indexOf('ٱلرَّحِيمِ');
        return raw.substring(idx + 'ٱلرَّحِيمِ'.length).trim();
      }
    }
    return ayah.arabicText;
  }

  void _showAyahActions(Ayah ayah, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final repo = ref.read(quranRepositoryProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetContext) {
        return FutureBuilder<bool>(
          future: repo.isBookmarked(ayah.contentId),
          builder: (context, snapshot) {
            final isBookmarked = snapshot.data ?? false;

            return SafeArea(
              child: Padding(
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
                      title: Text(isArabic ? 'استماع لتلاوة الآية' : 'Play Ayah Recitation'),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        ref.read(quranAudioControllerProvider.notifier).playAyah(
                          ayah.surahNumber,
                          ayah.ayahNumberInSurah,
                          maxAyahsInSurah: _ayahs.length,
                        );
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
                        title: Text(isArabic ? 'نسخ ترجمة المعنى' : 'Copy Translation'),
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
            );
          },
        );
      },
    );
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
            final isPlayingThis = audioState.isPlaying &&
                audioState.currentSurahNumber == ayah.surahNumber &&
                audioState.currentAyahNumber == ayah.ayahNumberInSurah;

            return SafeArea(
              child: Padding(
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
                        Text(
                          isArabic
                              ? 'تعلّم النطق والترديد • الآية ${ayah.ayahNumberInSurah}'
                              : 'Learn Pronunciation • Ayah ${ayah.ayahNumberInSurah}',
                          style: AppTypography.cardTitle(context).copyWith(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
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
                          Text(
                            isArabic
                                ? 'القارئ: ${audioState.reciterNameArabic}'
                                : 'Reciter: ${audioState.reciterName}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                              fontWeight: FontWeight.w600,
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
                                Text(
                                  isArabic ? 'النطق الصوتي باللاتينية (ALA-LC)' : 'Phonetic Transliteration',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                  ),
                                ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Repeat Selector
                        Row(
                          children: [
                            Text(
                              isArabic ? 'التكرار: ' : 'Repeat: ',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            ...[1, 3, 5, 10].map((count) {
                              final isCur = audioState.repeatCount == count;
                              return Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: ChoiceChip(
                                  label: Text('${count}x', style: const TextStyle(fontSize: 11)),
                                  selected: isCur,
                                  onSelected: (_) => audioCtrl.setRepeatCount(count),
                                  visualDensity: VisualDensity.compact,
                                ),
                              );
                            }),
                          ],
                        ),
                        // Speed Selector (0.75x slow, 1.0x normal)
                        Row(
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
                            const SizedBox(width: 4),
                            ChoiceChip(
                              label: const Text('1.0x', style: TextStyle(fontSize: 11)),
                              selected: audioState.speed == 1.0,
                              onSelected: (_) => audioCtrl.setSpeed(1.0),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Big Play / Pause Ayah Button
                    FilledButton.icon(
                      onPressed: () {
                        audioCtrl.togglePlayPauseAyah(
                          ayah.surahNumber,
                          ayah.ayahNumberInSurah,
                          maxAyahsInSurah: _ayahs.length,
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.tealPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(
                        isPlayingThis ? Icons.pause_circle_filled : Icons.play_circle_filled,
                        size: 24,
                        color: AppColors.gold,
                      ),
                      label: Text(
                        isPlayingThis
                            ? (isArabic ? 'إيقاف الترديد مؤقتاً' : 'Pause Practice')
                            : (isArabic ? 'بدء الترديد والاستماع للآية' : 'Start Pronunciation Practice'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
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

    final firstAyah = _ayahs.isNotEmpty ? _ayahs.first : null;
    final topSubhead = firstAyah != null
        ? (isArabic
            ? 'الجزء ${firstAyah.juz} • الصفحة ${firstAyah.page}'
            : '${l10n.juzLabel} ${firstAyah.juz} • ${l10n.pageLabel} ${firstAyah.page}')
        : '';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              surahTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (topSubhead.isNotEmpty)
              Text(
                topSubhead,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.gold : AppColors.goldMuted,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        actions: [
          // Transliteration toggle button
          IconButton(
            icon: Icon(
              _showTransliteration ? Icons.record_voice_over : Icons.record_voice_over_outlined,
              color: _showTransliteration ? AppColors.gold : null,
              size: 20,
            ),
            tooltip: isArabic ? 'نطق الآيات باللاتينية' : 'Toggle Pronunciation',
            onPressed: () {
              setState(() {
                _showTransliteration = !_showTransliteration;
              });
            },
          ),
          if (isArabic) ...[
            // Arabic mode: Toggle English translation
            IconButton(
              icon: Icon(
                showTranslation ? Icons.translate : Icons.translate_outlined,
                color: showTranslation ? AppColors.gold : null,
                size: 20,
              ),
              tooltip: 'ترجمة المعاني بالإنجليزية',
              onPressed: () {
                setState(() {
                  _showTranslationOverride = !showTranslation;
                });
              },
            ),
          ] else ...[
            // English mode: Toggle Arabic Quran text
            IconButton(
              icon: Icon(
                _showArabicInEnglishMode ? Icons.auto_stories : Icons.auto_stories_outlined,
                color: _showArabicInEnglishMode ? AppColors.gold : null,
                size: 20,
              ),
              tooltip: 'Toggle Arabic Quran',
              onPressed: () {
                setState(() {
                  _showArabicInEnglishMode = !_showArabicInEnglishMode;
                });
              },
            ),
            // English mode: Toggle Translation (Meaning)
            IconButton(
              icon: Icon(
                showTranslation ? Icons.translate : Icons.translate_outlined,
                color: showTranslation ? AppColors.gold : null,
                size: 20,
              ),
              tooltip: 'Toggle Meaning / Translation',
              onPressed: () {
                setState(() {
                  _showTranslationOverride = !showTranslation;
                });
              },
            ),
          ],
          // Reciter Selector Action
          IconButton(
            icon: const Icon(Icons.record_voice_over_outlined, size: 20),
            tooltip: isArabic ? 'اختيار القارئ' : 'Select Reciter',
            onPressed: () => showReciterSelectorBottomSheet(context, ref),
          ),
          // Reciters & Downloads Action
          IconButton(
            icon: const Icon(Icons.download_for_offline_outlined, size: 20),
            tooltip: isArabic ? 'القرّاء والتنزيلات' : 'Reciters & Downloads',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const RecitersDownloadsScreen(),
                ),
              );
            },
          ),
          // Font Size Action
          IconButton(
            icon: const Icon(Icons.format_size, size: 20),
            tooltip: isArabic ? 'تعديل حجم الخط' : 'Change Font Size',
            onPressed: _showFontSizeDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: AppSpacing.screenPadding,
                    child: Text(_errorMessage!, textAlign: TextAlign.center),
                  ),
                )
              : _buildReaderBody(context, isArabic, isDark, showTranslation),
      bottomSheet: QuranAudioPlayerBar(
        surahNumber: _currentSurahNumber,
        surahName: surahTitle,
      ),
      bottomNavigationBar: Container(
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
              '$_currentSurahNumber:${_ayahs.isNotEmpty ? _ayahs.first.ayahNumberInSurah : 1}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
            Consumer(
              builder: (context, ref, _) {
                final audioState = ref.watch(quranAudioControllerProvider);
                final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
                final isCurrentSurahPlaying =
                    audioState.currentSurahNumber == _currentSurahNumber && audioState.isPlaying;

                return AccessibleTapTarget(
                  semanticLabel: isCurrentSurahPlaying
                      ? (isArabic ? 'إيقاف التلاوة' : 'Pause recitation')
                      : (isArabic ? 'تشغيل التلاوة' : 'Play recitation'),
                  onTap: () => audioCtrl.togglePlayPause(_currentSurahNumber),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCurrentSurahPlaying ? Icons.pause : Icons.play_arrow,
                      color: AppColors.tealPrimary,
                      size: 22,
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

  Widget _buildReaderBody(
    BuildContext context,
    bool isArabic,
    bool isDark,
    bool showTranslation,
  ) {
    final bookmarks = ref.watch(bookmarksProvider);
    final bookmarkedContentIds =
        bookmarks.map((b) => b.contentId).toSet();
    final audioState = ref.watch(quranAudioControllerProvider);
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);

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

        final isAyahPlaying = audioState.isPlaying &&
            audioState.currentSurahNumber == _currentSurahNumber &&
            audioState.currentAyahNumber == ayah.ayahNumberInSurah;

        // Check if page boundary was crossed
        final bool isPageBoundary = previousAyah != null && ayah.page != previousAyah.page;
        final displayText = _getDisplayArabicText(ayah);
        final translation = _translations[ayah.ayahNumberInSurah];
        final transliteration = _transliterations[ayah.ayahNumberInSurah];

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
                        ],
                      )
                    // ------------------ ENGLISH MODE ------------------
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Arabic Uthmani Quran verse in English mode
                          if (_showArabicInEnglishMode || !showTranslation) ...[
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

                          // 3. English Translation (Pickthall 1930, Public Domain)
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
                FilterChip(
                  key: const Key('chip_translation'),
                  label: Text(
                    isArabic ? 'الترجمة الإنجليزية' : 'Translation',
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
                  onSelected: (val) {
                    setState(() {
                      _showTransliteration = val;
                    });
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
}
