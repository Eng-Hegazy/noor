import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_state_widget.dart';
import '../../../../data/database/drift/noor_database.dart' as db;
import '../../../../data/repositories/user_notes_repository.dart';
import '../../../../domain/entities/ayah.dart';
import '../../../../core/utils/perf_tracker.dart';
import 'reciters_downloads_screen.dart';

/// The production Qur'an home screen.
///
/// Features:
/// 1. Top App Bar with Settings action
/// 2. Live offline search across both Surah names and full Ayah texts
/// 3. Tabbed navigation: Surahs (1..114), Juz (1..30), and Bookmarks
/// 4. Direct navigation to the Verse-Flow reader
class QuranHomeScreen extends ConsumerStatefulWidget {
  const QuranHomeScreen({super.key});

  @override
  ConsumerState<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends ConsumerState<QuranHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<db.Surah> _allSurahs = [];
  List<db.Surah> _filteredSurahs = [];
  List<Ayah> _matchingAyahs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _searchController.addListener(_onSearchChanged);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(quranRepositoryProvider);
      final surahs = await repo.getAllSurahs();
      repo.prewarmTranslation();

      if (mounted) {
        setState(() {
          _allSurahs = surahs;
          _filteredSurahs = surahs;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _onSearchChanged() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _filteredSurahs = _allSurahs;
        _matchingAyahs = [];
      });
      return;
    }

    final lowerQuery = query.toLowerCase();
    final matchedSurahs = _allSurahs.where((s) {
      final matchesNumber = s.number.toString() == lowerQuery;
      final matchesArabic = s.nameArabic.contains(query);
      final matchesTranslit = s.nameTransliteration.toLowerCase().contains(lowerQuery);
      final matchesEnglish = s.nameEnglish.toLowerCase().contains(lowerQuery);
      return matchesNumber || matchesArabic || matchesTranslit || matchesEnglish;
    }).toList();

    setState(() {
      _filteredSurahs = matchedSurahs;
    });

    if (query.length >= 2) {
      try {
        final repo = ref.read(quranRepositoryProvider);
        final ayahs = await repo.searchAyahs(query);
        if (mounted && _searchController.text.trim() == query) {
          setState(() {
            _matchingAyahs = ayahs;
          });
        }
      } catch (_) {}
    } else {
      setState(() {
        _matchingAyahs = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSearchActive = _searchController.text.trim().isNotEmpty;

    final lastReadAsync = ref.watch(lastReadAyahProvider);

    return Scaffold(
      appBar: NoorAppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/noor_emblem.png',
              height: 28,
              width: 28,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Image.asset(
                'assets/images/noor_emblem_trans.png',
                height: 28,
                width: 28,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isArabic ? 'القرآن الكريم' : l10n.navQuran,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.record_voice_over_outlined),
            tooltip: isArabic ? 'القرّاء والتنزيلات' : 'Reciters & Audio',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const RecitersDownloadsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: isArabic ? 'إعدادات القراءة والمصحف' : 'Quran Reader Settings',
            onPressed: () => _showQuranDisplaySettingsSheet(context, isArabic, isDark),
          ),
        ],
        showSettings: true,
      ),
      body: Column(
        children: [
          // Screen Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isArabic ? 'القرآن الكريم' : 'The Holy Qur\'an',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.4,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isArabic
                      ? 'قراءة هادئة، واستكمال سهل من حيث توقفت'
                      : 'Calm reading and seamless continuation',
                  style: AppTypography.caption(context).copyWith(
                    color: AppColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: AppSpacing.xs,
            ),
            child: AppSearchField(
              controller: _searchController,
              hintText: isArabic
                  ? 'ابحث باسم السورة أو الآية...'
                  : 'Search Surahs or Ayah text...',
              onClear: () {
                _searchController.clear();
                _onSearchChanged();
              },
            ),
          ),

          // If search is active, show combined search results (Surahs + Ayahs)
          if (isSearchActive)
            Expanded(
              child: _buildSearchResults(context, isArabic, isDark),
            )
          else ...[
            // Resume Reading Hero (from prototype)
            lastReadAsync.maybeWhen(
              data: (info) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                  vertical: 6,
                ),
                child: AppCard(
                  onTap: () {
                    context.push('/quran/reader?surah=${info.surahNumber}&ayah=${info.ayahNumber}');
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.accentSubtle(context),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.accentBorder(context),
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: AppColors.accent(context),
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic ? 'أكمل قراءتك' : 'Continue Reading',
                              style: AppTypography.cardTitle(context).copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isArabic
                                  ? 'سورة ${info.surahNameArabic} · الآية ${info.ayahNumber}'
                                  : 'Surah ${info.surahNameEnglish} · Ayah ${info.ayahNumber}',
                              style: AppTypography.caption(context).copyWith(
                                color: AppColors.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurfaceSubtle : AppColors.mintSubtle,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isArabic ? 'متابعة' : 'Resume',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.mintAccent : AppColors.mintPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              isArabic ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                              size: 13,
                              color: isDark ? AppColors.mintAccent : AppColors.mintPrimary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              orElse: () => const SizedBox.shrink(),
            ),

            // Tab Bar
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              labelPadding: const EdgeInsets.symmetric(horizontal: 16),
              indicatorColor: isDark ? AppColors.gold : AppColors.tealPrimary,
              labelColor: isDark ? AppColors.gold : AppColors.tealPrimary,
              unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              tabs: [
                Tab(text: l10n.surahLabel),
                Tab(text: l10n.juzLabel),
                Tab(text: l10n.bookmarksTitle),
                Tab(text: isArabic ? 'الخواطر' : 'Notes'),
              ],
            ),

            // Tab Views
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator.adaptive())
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildSurahsTab(context, isArabic, isDark),
                        _buildJuzTab(context, isArabic, isDark),
                        _buildBookmarksTab(context, isArabic, isDark),
                        _buildNotesTab(context, isArabic, isDark),
                      ],
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, bool isArabic, bool isDark) {
    if (_filteredSurahs.isEmpty && _matchingAyahs.isEmpty) {
      return AppStateWidget.empty(
        icon: Icons.search_off,
        title: isArabic ? 'لم يتم العثور على سور' : 'No Surahs found',
        message: isArabic
            ? 'جرب البحث باسم سورة أخرى أو كلمة من الآية'
            : 'Try searching by a different Surah name or Ayah phrase',
      );
    }

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        // Matching Surahs Header
        if (_filteredSurahs.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              isArabic ? 'السور (${_filteredSurahs.length})' : 'Surahs (${_filteredSurahs.length})',
              style: AppTypography.caption(context).copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
          ),
          ..._filteredSurahs.map((surah) => _buildSurahCard(surah, isArabic, isDark)),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Matching Ayahs Header
        if (_matchingAyahs.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              isArabic ? 'الآيات الكريمة (${_matchingAyahs.length})' : 'Ayahs (${_matchingAyahs.length})',
              style: AppTypography.caption(context).copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
            ),
          ),
          ..._matchingAyahs.map((ayah) => _buildAyahResultCard(ayah, isArabic, isDark)),
        ],
      ],
    );
  }

  Widget _buildSurahCard(db.Surah surah, bool isArabic, bool isDark) {
    final isMeccan = surah.revelationPlace.toLowerCase() == 'meccan';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        onTap: () {
          PerfTracker.start('OpenQuranReader_Surah${surah.number}');
          context.push('/quran/reader?surah=${surah.number}');
        },
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceSubtle : const Color(0xFFF0F3FB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${surah.number}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? 'سُورَةُ ${surah.nameArabic}' : surah.nameTransliteration,
                    style: AppTypography.titleMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isArabic
                        ? '${surah.ayahCount} آية • ${isMeccan ? "مكية" : "مدنية"}'
                        : '${surah.nameEnglish} • ${surah.ayahCount} verses',
                    style: AppTypography.bodySmall(context),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!isArabic)
                  Text(
                    surah.nameArabic,
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 18,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accentSubtle(context),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.accentBorder(context),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    isMeccan ? (isArabic ? 'مكية' : 'Meccan') : (isArabic ? 'مدنية' : 'Medinan'),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accent(context),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAyahResultCard(Ayah ayah, bool isArabic, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        onTap: () => context.push('/quran/reader?surah=${ayah.surahNumber}&ayah=${ayah.ayahNumberInSurah}'),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isArabic
                        ? 'سورة ${ayah.surahNumber} • الآية ${ayah.ayahNumberInSurah}'
                        : 'Surah ${ayah.surahNumber} • Ayah ${ayah.ayahNumberInSurah}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                ),
                Text(
                  isArabic ? 'ص ${ayah.page}' : 'p. ${ayah.page}',
                  style: AppTypography.caption(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ayah.arabicText,
              style: const TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 18,
                height: 1.8,
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            FutureBuilder<String?>(
              future: ref.read(quranRepositoryProvider).getTransliterationForAyah(ayah.surahNumber, ayah.ayahNumberInSurah),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data != null && snapshot.data!.isNotEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      snapshot.data!,
                      style: TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahsTab(BuildContext context, bool isArabic, bool isDark) {
    if (_filteredSurahs.isEmpty) {
      return Center(
        child: Text(
          isArabic ? 'لم يتم العثور على سور' : 'No Surahs found',
          style: AppTypography.bodyMedium(context),
        ),
      );
    }

    return ListView.builder(
      padding: AppSpacing.screenPadding,
      itemCount: _filteredSurahs.length,
      itemBuilder: (context, index) {
        return _buildSurahCard(_filteredSurahs[index], isArabic, isDark);
      },
    );
  }

  Widget _buildJuzTab(BuildContext context, bool isArabic, bool isDark) {
    return ListView.builder(
      padding: AppSpacing.screenPadding,
      itemCount: 30,
      itemBuilder: (context, index) {
        final juzNumber = index + 1;
        // Find first surah of this juz
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: AppCard(
            onTap: () {
              // Direct navigation to reading view of this juz
              context.push('/quran/reader?surah=${_firstSurahOfJuz(juzNumber)}');
            },
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Text(
                    '$juzNumber',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'الجزء $juzNumber' : 'Juz $juzNumber',
                        style: AppTypography.titleMedium(context).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _juzSubtitle(juzNumber, isArabic),
                        style: AppTypography.caption(context),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_back_ios
                      : Icons.arrow_forward_ios,
                  size: 14,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _juzSubtitle(int juzNumber, bool isArabic) {
    final sNum = _firstSurahOfJuz(juzNumber);
    final surah = _allSurahs.where((s) => s.number == sNum).firstOrNull;
    if (surah == null) return '';
    return isArabic
        ? 'يبدأ بسورة ${surah.nameArabic}'
        : 'Starts with Surah ${surah.nameTransliteration}';
  }

  int _firstSurahOfJuz(int juz) {
    const juzSurahs = [
      1, 2, 2, 3, 4, 4, 5, 6, 7, 8, 9, 11, 12, 15, 17, 18, 21, 23, 25, 27,
      29, 33, 36, 39, 41, 46, 51, 58, 67, 78,
    ];
    if (juz >= 1 && juz <= 30) return juzSurahs[juz - 1];
    return 1;
  }

  Widget _buildBookmarksTab(BuildContext context, bool isArabic, bool isDark) {
    final l10n = AppLocalizations.of(context);
    final bookmarks = ref.watch(bookmarksProvider);

    if (bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border,
              size: 48,
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.noBookmarksMessage,
              style: AppTypography.cardTitle(context),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isArabic
                  ? 'اضغط على أي آية لحفظ فاصلة قراءة'
                  : 'Tap any ayah while reading to bookmark it',
              style: AppTypography.bodySmall(context),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: AppSpacing.screenPadding,
      itemCount: bookmarks.length,
      itemBuilder: (context, index) {
        final b = bookmarks[index];
        final parts = b.contentId.split(':');
        final surahNum = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
        final ayahNum = parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1;
        final surah = _allSurahs.where((s) => s.number == surahNum).firstOrNull;

        final surahName = isArabic
            ? (surah != null ? 'سُورَةُ ${surah.nameArabic}' : 'سورة $surahNum')
            : (surah != null ? 'Surah ${surah.nameTransliteration}' : 'Surah $surahNum');
        final ayahTitle = isArabic ? 'الآية $ayahNum' : 'Ayah $ayahNum';

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: AppCard(
            onTap: () => context.push('/quran/reader?surah=$surahNum&ayah=$ayahNum'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.bookmark, color: AppColors.gold, size: 22),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$surahName • $ayahTitle',
                        style: AppTypography.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isArabic
                            ? 'اضغط للمتابعة من هذه الآية'
                            : 'Tap to resume reading from this verse',
                        style: AppTypography.caption(context),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  tooltip: isArabic ? 'حذف الفاصلة' : 'Remove bookmark',
                  onPressed: () async {
                    await ref.read(bookmarksProvider.notifier).removeBookmark(b.contentId);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotesTab(BuildContext context, bool isArabic, bool isDark) {
    final notes = ref.watch(userNotesProvider);

    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.edit_note_outlined,
                size: 52,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                isArabic ? 'لا توجد خواطر وتأملات مسجلة بعد' : 'No reflections recorded yet',
                style: AppTypography.cardTitle(context),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isArabic
                    ? 'سجّل تدبرك وخواطرك أثناء قراءة أي آية كريمة في المصحف لتجدها محفوظة هنا دائماً'
                    : 'Write your thoughts and reflections on any verse while reading to see them here',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall(context),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: () => context.push('/quran/reader?surah=1&ayah=1'),
                icon: const Icon(Icons.menu_book),
                label: Text(isArabic ? 'بدء التلاوة والتدبر' : 'Start Reading & Reflecting'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: AppSpacing.screenPadding,
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        final surah = note.surahNumber != null
            ? _allSurahs.where((s) => s.number == note.surahNumber).firstOrNull
            : null;
        final surahName = isArabic
            ? (surah != null
                ? 'سورة ${surah.nameArabic}'
                : (note.surahNumber != null ? 'سورة ${note.surahNumber}' : ''))
            : (surah != null
                ? 'Surah ${surah.nameTransliteration}'
                : (note.surahNumber != null ? 'Surah ${note.surahNumber}' : ''));
        final verseRef =
            note.ayahNumber != null ? '$surahName (${note.ayahNumber})' : surahName;

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: AppCard(
            onTap: note.isVerseAttached
                ? () => context.push(
                      '/quran/reader?surah=${note.surahNumber}&ayah=${note.ayahNumber}',
                    )
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_note,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              note.title,
                              style: AppTypography.bodyMedium(context).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                      tooltip: isArabic ? 'حذف الخاطرة' : 'Delete note',
                      onPressed: () async {
                        await ref.read(userNotesProvider.notifier).delete(note.id);
                      },
                    ),
                  ],
                ),
                if (verseRef.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          verseRef,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                      ),
                      if (note.tags.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        ...note.tags.map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              '#$t',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  note.content,
                  style: AppTypography.bodySmall(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showQuranDisplaySettingsSheet(BuildContext context, bool isArabic, bool isDark) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetCtx) {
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
                      color: isDark ? Colors.white24 : Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.auto_stories,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      isArabic ? 'إعدادات القراءة والمصحف' : 'Quran Reader Settings',
                      style: AppTypography.cardTitle(context).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Script info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.verified, size: 16, color: isDark ? AppColors.gold : AppColors.tealPrimary),
                          const SizedBox(width: 6),
                          Text(
                            isArabic ? 'رسم المصحف المعتمد' : 'Verified Quranic Script',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isArabic
                            ? 'رواية حفص عن عاصم بالرسم العثماني المطابق لمصحف المدينة النبوية (1440 هـ / 2018 م). النص في الملك العام العالمي.'
                            : 'Hafs from Asim, Uthmani script conforming to Madinah Mushaf (1440 AH / 2018 CE). Public Domain.',
                        style: AppTypography.caption(context).copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Translation info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.translate, size: 16, color: isDark ? AppColors.gold : AppColors.tealPrimary),
                          const SizedBox(width: 6),
                          Text(
                            isArabic ? 'ترجمة المعاني بالإنجليزية' : 'English Translation',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isArabic
                            ? 'ترجمة القرآن الواضح (The Clear Quran) بقلم طلال عيتاني. مرخصة برخصة المشاع الإبداعي (CC BY-ND 4.0) مع تصريح كتابي صريح للاستخدام والتوزيع التجاري بدون تغيير النص.'
                            : 'The Clear Quran by Talal Itani. Licensed under CC BY-ND 4.0 with explicit author permission for digital and commercial redistribution with verbatim text.',
                        style: AppTypography.caption(context).copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Quick actions: Reciters & Provenance
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.record_voice_over_outlined, size: 16),
                        label: Text(isArabic ? 'القرّاء والتنزيلات' : 'Reciters & Audio'),
                        onPressed: () {
                          Navigator.pop(sheetCtx);
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const RecitersDownloadsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        icon: const Icon(Icons.policy_outlined, size: 16),
                        label: Text(isArabic ? 'سجل المصادر' : 'Provenance'),
                        onPressed: () {
                          Navigator.pop(sheetCtx);
                          context.push('/provenance');
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
