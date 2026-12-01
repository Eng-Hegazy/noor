import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_state_widget.dart';
import '../../../sharing/presentation/screens/sharing_home_screen.dart';
import '../../data/names_of_allah_data.dart';

class NamesOfAllahScreen extends StatefulWidget {
  const NamesOfAllahScreen({super.key});

  @override
  State<NamesOfAllahScreen> createState() => _NamesOfAllahScreenState();
}

class _NamesOfAllahScreenState extends State<NamesOfAllahScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<NameOfAllah> _filteredNames = kNamesOfAllah;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static String _stripTashkeel(String text) {
    return text.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _filteredNames = kNamesOfAllah;
      });
      return;
    }

    final cleanQuery = _stripTashkeel(query);

    setState(() {
      _filteredNames = kNamesOfAllah.where((n) {
        final matchesNum = n.number.toString() == query;
        final cleanName = _stripTashkeel(n.nameArabic);
        final matchesAr = cleanName.contains(cleanQuery) ||
            _stripTashkeel(n.meaningArabic).contains(cleanQuery) ||
            n.nameArabic.contains(query) ||
            n.meaningArabic.contains(query);
        final matchesEn = n.transliteration.toLowerCase().contains(query) ||
            n.meaningEnglish.toLowerCase().contains(query);
        final matchesRef = n.quranicCitation.toLowerCase().contains(query);
        return matchesNum || matchesAr || matchesEn || matchesRef;
      }).toList();
    });
  }

  void _showNameDetailsModal(BuildContext context, NameOfAllah name, bool isArabic, bool isDark) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                Center(
                  child: AppBadge(
                    label: '${name.number} / 99',
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    name.nameArabic,
                    style: TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: 34,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    name.transliteration,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'المعنى والدلالة الإيمانية:' : 'Spiritual Meaning:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isArabic ? name.meaningArabic : name.meaningEnglish,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isArabic ? name.meaningEnglish : name.meaningArabic,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.menu_book,
                      size: 16,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${isArabic ? "الشاهد القرآني: " : "Quran Citation: "}${name.quranicCitation}',
                      style: AppTypography.caption(context).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final text =
                              '${name.nameArabic} (${name.transliteration})\n${name.meaningArabic}\n${name.meaningEnglish}\n${name.quranicCitation}';
                          Clipboard.setData(ClipboardData(text: text));
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isArabic ? 'تم نسخ بيانات الاسم' : 'Copied to clipboard'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: Text(isArabic ? 'نسخ' : 'Copy'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          context.push(
                            '/sharing',
                            extra: ShareCardPayload(
                              contentType: ShareContentType.hadith,
                              arabicText: '${name.nameArabic}\n«${name.meaningArabic}»',
                              englishText: '${name.transliteration} — ${name.meaningEnglish}',
                              reference: name.quranicCitation,
                              narratorArabic: 'من أسماء الله الحسنى [${name.number}/99]',
                              narratorEnglish: 'Names of Allah [${name.number}/99] • ${name.transliteration}',
                            ),
                          );
                        },
                        icon: const Icon(Icons.palette_outlined, size: 16),
                        label: Text(isArabic ? 'تصميم بطاقة' : 'Share Card'),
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

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'أسماء الله الحسنى' : 'Names of Allah (99)'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: AppSpacing.sm,
            ),
            child: AppSearchField(
              controller: _searchController,
              hintText: isArabic
                  ? 'ابحث في أسماء الله الحسنى أو المعاني أو رقم الاسم...'
                  : 'Search Names, meanings, or number...',
              onClear: () {
                _searchController.clear();
                _onSearchChanged();
              },
            ),
          ),

          // Hadith / Ayat Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base, vertical: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isArabic
                    ? '«إِنَّ لِلَّهِ تِسْعَةً وَتِسْعِينَ اسْمًا، مِائَةً إِلاَّ وَاحِدًا، مَنْ أَحْصَاهَا دَخَلَ الْجَنَّةَ» (متفق عليه)'
                    : '"Indeed, Allah has 99 names, one hundred minus one; whoever enumerates them will enter Paradise." (Bukhari & Muslim)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base, vertical: 2),
            child: Text(
              isArabic
                  ? 'ملاحظة: هذا السرد مستمد من رواية الإمام الترمذي المشهورة، والمعاني والشواهد مأخوذة من كتب التفسير وشروح الحديث المعتمدة.'
                  : 'Note: Enumeration follows the famous narration in At-Tirmidhi with meanings derived from authoritative classical commentaries.',
              style: AppTypography.caption(context).copyWith(
                fontSize: 10,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 6),

          // Grid / List View
          Expanded(
            child: _filteredNames.isEmpty
                ? AppStateWidget.empty(
                    title: isArabic ? 'لم يتم العثور على نتائج' : 'No matching Names found',
                    message: isArabic
                        ? 'جرب البحث بكلمات مختلفة أو برقم الاسم'
                        : 'Try searching with different terms or number',
                  )
                : ListView.builder(
                    padding: AppSpacing.screenPadding,
                    itemCount: _filteredNames.length,
                    itemBuilder: (context, index) {
                      final item = _filteredNames[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          onTap: () => _showNameDetailsModal(context, item, isArabic, isDark),
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: (isDark ? AppColors.gold : AppColors.tealPrimary)
                                      .withValues(alpha: 0.15),
                                ),
                                child: Text(
                                  '${item.number}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item.nameArabic,
                                          style: const TextStyle(
                                            fontFamily: 'AmiriQuran',
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          item.transliteration,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isArabic ? item.meaningArabic : item.meaningEnglish,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodySmall(context),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
