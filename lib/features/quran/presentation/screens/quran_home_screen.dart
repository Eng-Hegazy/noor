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
import '../../../../data/database/drift/noor_database.dart' as db;
import '../../../../domain/entities/ayah.dart';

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
    _tabController = TabController(length: 3, vsync: this);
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

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navQuran),
        showSettings: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: AppSpacing.sm,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: isArabic
                    ? 'ابحث في أسماء السور أو نص الآيات...'
                    : 'Search Surahs or Ayah text...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  borderSide: BorderSide(
                    color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  borderSide: BorderSide(
                    color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  ),
                ),
              ),
            ),
          ),

          // If search is active, show combined search results (Surahs + Ayahs)
          if (isSearchActive)
            Expanded(
              child: _buildSearchResults(context, isArabic, isDark),
            )
          else ...[
            // Tab Bar
            TabBar(
              controller: _tabController,
              indicatorColor: isDark ? AppColors.gold : AppColors.tealPrimary,
              labelColor: isDark ? AppColors.gold : AppColors.tealPrimary,
              unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              tabs: [
                Tab(text: l10n.surahLabel),
                Tab(text: l10n.juzLabel),
                Tab(text: l10n.bookmarksTitle),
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
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 48, color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
              const SizedBox(height: AppSpacing.md),
              Text(
                isArabic ? 'لم يتم العثور على سور' : 'No Surahs found',
                style: AppTypography.cardTitle(context),
              ),
            ],
          ),
        ),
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
        onTap: () => context.push('/quran/reader?surah=${surah.number}'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isMeccan ? (isArabic ? 'مكية' : 'Meccan') : (isArabic ? 'مدنية' : 'Medinan'),
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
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
}
