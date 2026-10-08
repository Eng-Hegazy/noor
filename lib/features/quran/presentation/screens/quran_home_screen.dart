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
import '../../../../core/widgets/ayah_rosette.dart';
import '../../../../data/database/drift/noor_database.dart' as db;

/// The production Qur'an home screen.
///
/// Features:
/// 1. Top App Bar with Settings action
/// 2. Live offline search bar (filter by name, number)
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
  List<db.Bookmark> _bookmarks = [];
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
      final bookmarks = await repo.getBookmarks();

      if (mounted) {
        setState(() {
          _allSurahs = surahs;
          _filteredSurahs = surahs;
          _bookmarks = bookmarks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() => _filteredSurahs = _allSurahs);
      return;
    }

    setState(() {
      _filteredSurahs = _allSurahs.where((s) {
        final matchesNumber = s.number.toString() == query;
        final matchesArabic = s.nameArabic.contains(query);
        final matchesTranslit = s.nameTransliteration.toLowerCase().contains(query);
        final matchesEnglish = s.nameEnglish.toLowerCase().contains(query);
        return matchesNumber || matchesArabic || matchesTranslit || matchesEnglish;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                hintText: l10n.quranSearchHint,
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
                      _buildSurahsTab(context),
                      _buildJuzTab(context),
                      _buildBookmarksTab(context),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahsTab(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_filteredSurahs.isEmpty) {
      return Center(
        child: Text(
          'No Surahs found',
          style: AppTypography.bodyMedium(context),
        ),
      );
    }

    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: _filteredSurahs.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        final surah = _filteredSurahs[index];
        final isMeccan = surah.revelationPlace.toLowerCase() == 'meccan';

        return AppCard(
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
                      surah.nameTransliteration,
                      style: AppTypography.titleMedium(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.nameEnglish} • ${surah.ayahCount} verses',
                      style: AppTypography.bodySmall(context),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    surah.nameArabic,
                    style: AppTypography.quranVerse(context, fontSize: 18),
                    textDirection: TextDirection.rtl,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isMeccan ? 'Meccan' : 'Medinan',
                      style: TextStyle(
                        fontSize: 9,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildJuzTab(BuildContext context) {
    // 30 Juz standard index table
    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: 30,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        final juzNumber = index + 1;
        return AppCard(
          onTap: () {
            // Navigate to first surah of this Juz
            final startSurah = _getJuzStartSurah(juzNumber);
            context.push('/quran/reader?surah=$startSurah');
          },
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              AyahRosette(ayahNumber: juzNumber, size: 36),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Juz $juzNumber',
                      style: AppTypography.titleMedium(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getJuzDescription(juzNumber),
                      style: AppTypography.bodySmall(context),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookmarksTab(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bookmark_border, size: 48, color: AppColors.gold),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.noBookmarksMessage,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium(context),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: AppSpacing.screenPadding,
      itemCount: _bookmarks.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        final bookmark = _bookmarks[index];
        // Parse contentId e.g. "quran:1:1"
        final parts = bookmark.contentId.split(':');
        final surahNum = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
        final ayahNum = parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1;

        return AppCard(
          onTap: () => context.push('/quran/reader?surah=$surahNum&ayah=$ayahNum'),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.bookmark, color: AppColors.gold),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Surah $surahNum, Ayah $ayahNum',
                      style: AppTypography.titleMedium(context),
                    ),
                    if (bookmark.note != null && bookmark.note!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(bookmark.note!, style: AppTypography.bodySmall(context)),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        );
      },
    );
  }

  int _getJuzStartSurah(int juzNumber) {
    // Starting surah for each of the 30 Juz
    const starts = [
      1, 2, 2, 3, 4, 4, 5, 6, 7, 8, 9, 11, 12, 15, 17, 18, 21, 23, 25, 27, 29, 33, 36, 39, 41, 46, 51, 58, 67, 78,
    ];
    if (juzNumber >= 1 && juzNumber <= 30) {
      return starts[juzNumber - 1];
    }
    return 1;
  }

  String _getJuzDescription(int juzNumber) {
    const descs = [
      'Al-Fatihah 1:1 – Al-Baqarah 2:141',
      'Al-Baqarah 2:142 – Al-Baqarah 2:252',
      'Al-Baqarah 2:253 – Ali `Imran 3:92',
      'Ali `Imran 3:93 – An-Nisa 4:23',
      'An-Nisa 4:24 – An-Nisa 4:147',
      'An-Nisa 4:148 – Al-Ma`idah 5:81',
      'Al-Ma`idah 5:82 – Al-An`am 6:110',
      'Al-An`am 6:111 – Al-A`raf 7:87',
      'Al-A`raf 7:88 – Al-Anfal 8:40',
      'Al-Anfal 8:41 – At-Tawbah 9:92',
      'At-Tawbah 9:93 – Hud 11:5',
      'Hud 11:6 – Yusuf 12:52',
      'Yusuf 12:53 – Ibrahim 14:52',
      'Al-Hijr 15:1 – An-Nahl 16:128',
      'Al-Isra 17:1 – Al-Kahf 18:74',
      'Al-Kahf 18:75 – Ta-Ha 20:135',
      'Al-Anbiya 21:1 – Al-Hajj 22:78',
      'Al-Mu`minun 23:1 – Al-Furqan 25:20',
      'Al-Furqan 25:21 – An-Naml 27:55',
      'An-Naml 27:56 – Al-`Ankabut 29:45',
      'Al-`Ankabut 29:46 – Al-Ahzab 33:30',
      'Al-Ahzab 33:31 – Ya-Sin 36:27',
      'Ya-Sin 36:28 – Az-Zumar 39:31',
      'Az-Zumar 39:32 – Fussilat 41:46',
      'Fussilat 41:47 – Al-Jathiyah 45:37',
      'Al-Ahqaf 46:1 – Adh-Dhariyat 51:30',
      'Adh-Dhariyat 51:31 – Al-Hadid 57:29',
      'Al-Mujadila 58:1 – At-Tahrim 66:12',
      'Al-Mulk 67:1 – Al-Mursalat 77:50',
      'An-Naba 78:1 – An-Nas 114:6',
    ];
    if (juzNumber >= 1 && juzNumber <= 30) {
      return descs[juzNumber - 1];
    }
    return '';
  }
}
