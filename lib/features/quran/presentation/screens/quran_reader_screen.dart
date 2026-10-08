import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ayah_rosette.dart';
import '../../../../core/widgets/page_boundary_divider.dart';
import '../../../../data/database/drift/noor_database.dart' as db;
import '../../../../domain/entities/ayah.dart';

/// The accessible Verse-Flow Qur'an reader screen.
///
/// Implements the approved single active reading mode in V1.
/// Renders authentic Tanzil Uthmani text with generous line-heights (2.1),
/// inline geometric rosettes, spatial page boundary markers, and
/// persistent reading position saving.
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
  late ScrollController _scrollController;
  List<Ayah> _ayahs = [];
  db.Surah? _surahMetadata;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _currentSurahNumber = widget.initialSurahNumber;
    _scrollController = ScrollController();
    _loadSurah(_currentSurahNumber);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSurah(int surahNumber) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(quranRepositoryProvider);
      final ayahs = await repo.getSurah(surahNumber);
      final metadata = await repo.getSurahMetadata(surahNumber);

      // Save last read position in SQLite
      await repo.saveLastRead(
        surahNumber: surahNumber,
        ayahNumber: widget.initialAyahNumber,
      );

      if (mounted) {
        setState(() {
          _currentSurahNumber = surahNumber;
          _ayahs = ayahs;
          _surahMetadata = metadata;
          _isLoading = false;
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

  void _showAyahActions(Ayah ayah, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                      '${_surahMetadata?.nameArabic ?? ''} • ${ayah.surahNumber}:${ayah.ayahNumberInSurah}',
                      style: AppTypography.cardTitle(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Juz ${ayah.juz} • Page ${ayah.page}',
                      style: AppTypography.caption(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ListTile(
                      leading: Icon(
                        isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add_outlined,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(isBookmarked ? 'Remove Bookmark' : 'Add Bookmark'),
                      onTap: () async {
                        if (isBookmarked) {
                          await repo.removeBookmark(ayah.contentId);
                        } else {
                          await repo.addBookmark(contentId: ayah.contentId);
                        }
                        if (context.mounted) {
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isBookmarked ? 'Bookmark removed' : 'Bookmark saved',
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
                      title: const Text('Copy Arabic Text'),
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: ayah.arabicText));
                        if (context.mounted) {
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Ayah text copied to clipboard'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Source: ${ayah.provenance.sourceName} • ${ayah.provenance.license}',
                      style: AppTypography.caption(context).copyWith(
                        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                        fontSize: 10,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final surahTitle = _surahMetadata != null
        ? (isArabic ? 'سورة ${_surahMetadata!.nameArabic}' : 'Surah ${_surahMetadata!.nameTransliteration}')
        : '${l10n.surahLabel} $_currentSurahNumber';

    final firstAyah = _ayahs.isNotEmpty ? _ayahs.first : null;
    final topSubhead = firstAyah != null
        ? '${l10n.juzLabel} ${firstAyah.juz} • ${l10n.pageLabel} ${firstAyah.page}'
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
          if (_currentSurahNumber > 1)
            AccessibleTapTarget(
              semanticLabel: isArabic ? 'السورة السابقة' : 'Previous Surah',
              onTap: () => _loadSurah(_currentSurahNumber - 1),
              child: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_forward_ios
                    : Icons.arrow_back_ios_new,
                size: 18,
              ),
            ),
          if (_currentSurahNumber < 114)
            AccessibleTapTarget(
              semanticLabel: isArabic ? 'السورة التالية' : 'Next Surah',
              onTap: () => _loadSurah(_currentSurahNumber + 1),
              child: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_back_ios_new
                    : Icons.arrow_forward_ios,
                size: 18,
              ),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium(context),
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: () => _loadSurah(_currentSurahNumber),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Determine if Bismillah should be shown in header
    // Al-Fatihah (1) has Bismillah as verse 1. At-Tawbah (9) has no Bismillah.
    final showBismillahHeader = _currentSurahNumber != 1 && _currentSurahNumber != 9;

    return ListView.builder(
      controller: _scrollController,
      padding: AppSpacing.screenPadding,
      itemCount: _ayahs.length + 1, // Header + verses
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildSurahHeader(context, showBismillahHeader);
        }

        final ayah = _ayahs[index - 1];
        final previousAyah = index > 1 ? _ayahs[index - 2] : null;

        // Check if page boundary was crossed
        final bool isPageBoundary = previousAyah != null && ayah.page != previousAyah.page;

        return Column(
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
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 4),
                child: Text.rich(
                  TextSpan(
                    style: AppTypography.quranVerse(context),
                    children: [
                      TextSpan(text: ayah.arabicText),
                      const TextSpan(text: ' '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: AyahRosette(
                            ayahNumber: ayah.ayahNumberInSurah,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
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
    final metadata = _surahMetadata;
    if (metadata == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
            ),
            child: Column(
              children: [
                Text(
                  'سُورَةُ ${metadata.nameArabic}',
                  style: AppTypography.quranVerse(context, fontSize: 22).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                Text(
                  '${metadata.nameEnglish} • ${metadata.ayahCount} Verses • ${metadata.revelationPlace.toUpperCase()}',
                  style: AppTypography.caption(context).copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (showBismillah) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
              style: AppTypography.quranVerse(context, fontSize: 20),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const Divider(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
