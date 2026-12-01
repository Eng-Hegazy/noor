import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/models/fasting_record.dart';
import '../../../../data/repositories/fasting_repository.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../core/providers/location_provider.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../data/repositories/khatmah_repository.dart';
import '../../../sharing/presentation/screens/sharing_home_screen.dart';

/// Screen for Ramadan, fasting tracker, verified Iftar Duas, and Taraweeh prayer tracking.
class RamadanHubScreen extends ConsumerStatefulWidget {
  const RamadanHubScreen({super.key});

  @override
  ConsumerState<RamadanHubScreen> createState() => _RamadanHubScreenState();
}

class _RamadanHubScreenState extends ConsumerState<RamadanHubScreen> {
  int _taraweehRakaat = 0;
  bool _witrPrayed = false;

  String _formatDuration(Duration d) {
    if (d.isNegative) return '00:00';
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '--:--';
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _getFastingTypeName(FastingType type, bool isArabic) {
    switch (type) {
      case FastingType.ramadan:
        return isArabic ? 'فرض رمضان المبارك' : 'Ramadan Obligatory Fast';
      case FastingType.qada:
        return isArabic ? 'قضاء صيام فائت' : 'Make-up Fast (Qada)';
      case FastingType.voluntaryMonday:
        return isArabic ? 'سنة الإثنين' : 'Monday Sunnah Fast';
      case FastingType.voluntaryThursday:
        return isArabic ? 'سنة الخميس' : 'Thursday Sunnah Fast';
      case FastingType.whiteDays:
        return isArabic ? 'الأيام البيض (13، 14، 15)' : 'White Days (13, 14, 15)';
      case FastingType.ashura:
        return isArabic ? 'يوم عاشوراء' : 'Day of Ashura';
      case FastingType.arafah:
        return isArabic ? 'يوم عرفة' : 'Day of Arafah';
      case FastingType.shawwalSix:
        return isArabic ? 'الست من شوال' : 'Six Days of Shawwal';
      case FastingType.custom:
        return isArabic ? 'صيام تطوع' : 'Voluntary Fast';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final location = ref.watch(userLocationProvider);
    final settings = ref.watch(appSettingsProvider);
    final prayerService = ref.watch(prayerTimeServiceProvider);
    final prayerSchedule = prayerService.calculateSchedule(
      latitude: location.latitude,
      longitude: location.longitude,
      timezoneId: location.timezoneId,
      date: now,
      calculationMethod: settings.calculationMethod,
      madhhab: settings.madhhab,
      manualAdjustmentMinutes: settings.manualAdjustmentMinutes,
    );
    final fastingRecords = ref.watch(fastingRecordsProvider);
    final khatmah = ref.watch(khatmahProvider);

    final todayRecord = fastingRecords.cast<FastingRecord?>().firstWhere(
          (r) => r?.dateString == todayStr,
          orElse: () => null,
        );
    final isTodayFasting = todayRecord != null && todayRecord.isCompleted;

    // Fasting countdown calculation
    final fajrTime = prayerSchedule.fajr;
    final maghribTime = prayerSchedule.maghrib;
    String countdownLabel = '';
    String countdownValue = '--:--';
    bool isCurrentlyFasting = false;

    if (now.isAfter(fajrTime) && now.isBefore(maghribTime)) {
      isCurrentlyFasting = true;
      final diff = maghribTime.difference(now);
      countdownLabel = isArabic ? 'متبقي على موعد الإفطار (المغرب)' : 'Time remaining until Iftar';
      countdownValue = _formatDuration(diff);
    } else if (now.isBefore(fajrTime)) {
      final diff = fajrTime.difference(now);
      countdownLabel = isArabic ? 'متبقي على الإمساك والسحور (الفجر)' : 'Time remaining until Suhoor / Imsak';
      countdownValue = _formatDuration(diff);
    } else {
      // After maghrib
      final tomorrowFajr = fajrTime.add(const Duration(days: 1));
      final diff = tomorrowFajr.difference(now);
      countdownLabel = isArabic ? 'تقبل الله صيامكم • متبقي على فجر الغد' : 'May Allah accept • Next Fajr in';
      countdownValue = _formatDuration(diff);
    }

    final thisMonthPrefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final monthFastsCount = fastingRecords
        .where((r) => r.dateString.startsWith(thisMonthPrefix) && r.isCompleted)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'رمضان ومتابعة الصيام' : 'Ramadan & Fasting Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: isArabic ? 'مشاركة بطاقة دعاء الإفطار' : 'Share Iftar Dua',
            onPressed: () => context.push(
              '/sharing',
              extra: const ShareCardPayload(
                contentType: ShareContentType.hadith,
                arabicText: 'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الأَجْرُ إِنْ شَاءَ اللَّهُ',
                englishText: '',
                reference: 'Sunan Abi Dawud 2357',
                narratorArabic: 'دعاء الإفطار المأثور',
                narratorEnglish: 'Authentic Prophetic Iftar Dua',
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // 1. Next Fast / Meal Countdown Card
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isCurrentlyFasting ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isCurrentlyFasting
                              ? (isArabic ? 'وقت الصيام جاري' : 'Fasting in Progress')
                              : (isArabic ? 'وقت الإفطار / السحور' : 'Iftar / Suhoor Window'),
                          style: AppTypography.cardTitle(context),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isCurrentlyFasting
                            ? (isArabic ? 'صائم' : 'Fasting')
                            : (isArabic ? 'مفطر' : 'Eating Allowed'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  countdownValue,
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                ),
                Text(
                  countdownLabel,
                  style: AppTypography.caption(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          isArabic ? 'الإمساك / الفجر' : 'Imsak / Fajr',
                          style: AppTypography.caption(context),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTime(fajrTime),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    Container(width: 1, height: 28, color: Colors.grey.withValues(alpha: 0.3)),
                    Column(
                      children: [
                        Text(
                          isArabic ? 'الإفطار / المغرب' : 'Iftar / Maghrib',
                          style: AppTypography.caption(context),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTime(maghribTime),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 2. Today's Fast Check-in & Logger
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic ? 'تسجيل صيام اليوم' : "Today's Fast Log",
                      style: AppTypography.cardTitle(context),
                    ),
                    Text(
                      isArabic ? '$monthFastsCount أيام هذا الشهر' : '$monthFastsCount days this month',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref.read(fastingRecordsProvider.notifier).toggleFast(
                          todayStr,
                          todayRecord?.type ?? FastingType.ramadan,
                        );
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isTodayFasting
                          ? (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15)
                          : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.04)),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isTodayFasting
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark ? Colors.white24 : Colors.black12),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isTodayFasting ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: isTodayFasting
                              ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                              : Colors.grey,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTodayFasting
                                    ? (isArabic ? 'صائم اليوم بإذن الله' : 'Fasting Today')
                                    : (isArabic ? 'اضغط لتسجيل صيام اليوم' : 'Tap to log today as fasted'),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              if (isTodayFasting)
                                Text(
                                  _getFastingTypeName(todayRecord.type, isArabic),
                                  style: AppTypography.caption(context),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isTodayFasting) ...[
                  const SizedBox(height: 12),
                  Text(
                    isArabic ? 'نوع الصيام:' : 'Fast Type:',
                    style: AppTypography.caption(context),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      FastingType.ramadan,
                      FastingType.qada,
                      FastingType.voluntaryMonday,
                      FastingType.voluntaryThursday,
                      FastingType.whiteDays,
                      FastingType.custom,
                    ].map((type) {
                      final isSelected = todayRecord.type == type;
                      return ChoiceChip(
                        label: Text(
                          _getFastingTypeName(type, isArabic),
                          style: const TextStyle(fontSize: 11),
                        ),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) {
                            HapticFeedback.selectionClick();
                            ref.read(fastingRepositoryProvider).logFast(
                                  FastingRecord(dateString: todayStr, type: type),
                                );
                            ref.invalidate(fastingRecordsProvider);
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 3. Verified Iftar & Suhoor Authentic Duas
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isArabic ? 'أدعية الإفطار والسحور المأثورة' : 'Authentic Fasting Duas',
                          style: AppTypography.cardTitle(context),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildDuaCard(
                  title: isArabic ? 'دعاء الإفطار (الأصح ثبوتاً)' : 'Primary Iftar Dua',
                  arabicText: 'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ العُرُوقُ، وَثَبَتَ الأَجْرُ إِنْ شَاءَ اللهُ',
                  meaning: isArabic
                      ? 'رواه أبو داود (رقم 2357)، وحسنه وصححه الألباني والدارقطني.'
                      : 'Narrated by Abu Dawood (2357); classed as Sahih by Al-Albani.',
                  context: context,
                  isArabic: isArabic,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                _buildDuaCard(
                  title: isArabic ? 'دعاء الإفطار المشهور' : 'Secondary Iftar Dua',
                  arabicText: 'اللَّهُمَّ إِنِّي لَكَ صُمْتُ، وَعَلَى رِزْقِكَ أَفْطَرْتُ',
                  meaning: isArabic
                      ? 'رواه أبو داود (رقم 2358) مرسلاً، ويستأنس به في الإفطار.'
                      : 'Narrated by Abu Dawood (2358) mursal.',
                  context: context,
                  isArabic: isArabic,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                _buildDuaCard(
                  title: isArabic ? 'دعاء الإفطار عند أهل بيت' : 'Dua when breaking fast with others',
                  arabicText: 'أَفْطَرَ عِنْدَكُمُ الصَّائِمُونَ، وَأَكَلَ طَعَامَكُمُ الأَبْرَارُ، وَصَلَّتْ عَلَيْكُمُ المَلَائِكَةُ',
                  meaning: isArabic
                      ? 'رواه أبو داود (رقم 3854) والإمام أحمد، وصححه الألباني.'
                      : 'Narrated by Abu Dawood (3854) and Ahmad; classed as Sahih by Al-Albani.',
                  context: context,
                  isArabic: isArabic,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                _buildDuaCard(
                  title: isArabic ? 'فضل بركة السحور' : 'Virtue of Suhoor',
                  arabicText: 'تَسَحَّرُوا فَإِنَّ فِي السَّحُورِ بَرَكَةً',
                  meaning: isArabic
                      ? 'متفق عليه: رواه البخاري (1923) ومسلم (1095).'
                      : 'Muttafaqun \'Alayh: Sahih al-Bukhari (1923), Sahih Muslim (1095).',
                  context: context,
                  isArabic: isArabic,
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 4. Taraweeh & Qiyam Prayer Counter
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.mosque_outlined,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isArabic ? 'عداد صلاة التراويح والقيام' : 'Taraweeh & Qiyam Tracker',
                          style: AppTypography.cardTitle(context),
                        ),
                      ],
                    ),
                    if (_taraweehRakaat > 0 || _witrPrayed)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _taraweehRakaat = 0;
                            _witrPrayed = false;
                          });
                        },
                        child: Text(isArabic ? 'إعادة ضبط' : 'Reset'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$_taraweehRakaat',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isArabic ? 'ركعات تراويح مكتملة' : 'Taraweeh Rakaat',
                      style: AppTypography.cardTitle(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _taraweehRakaat = (_taraweehRakaat + 2).clamp(0, 36);
                          });
                        },
                        icon: const Icon(Icons.add),
                        label: Text(isArabic ? '+٢ ركعتين' : '+2 Rakaat'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _taraweehRakaat > 0
                            ? () {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  _taraweehRakaat = (_taraweehRakaat - 2).clamp(0, 36);
                                });
                              }
                            : null,
                        icon: const Icon(Icons.remove),
                        label: Text(isArabic ? '-٢ ركعتين' : '-2 Rakaat'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _witrPrayed,
                  title: Text(
                    isArabic ? 'تمت صلاة الشفع والوتر بحمد الله' : 'Witr prayer completed',
                    style: const TextStyle(fontSize: 13),
                  ),
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _witrPrayed = val ?? false;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 5. Khatmah Quran Link Card
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_stories,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isArabic ? 'ختمة القرآن في رمضان' : 'Ramadan Quran Khatmah',
                          style: AppTypography.cardTitle(context),
                        ),
                      ],
                    ),
                    Text(
                      '${(khatmah.progressPercent * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: khatmah.progressPercent,
                  backgroundColor: isDark ? Colors.white12 : Colors.black12,
                  valueColor: AlwaysStoppedAnimation(isDark ? AppColors.gold : AppColors.tealPrimary),
                ),
                const SizedBox(height: 10),
                Text(
                  isArabic
                      ? 'الصفحة ${khatmah.currentPage} من 604 • الهدف اليومي: ${khatmah.dailyTargetPages} صفحة'
                      : 'Page ${khatmah.currentPage} of 604 • Daily Target: ${khatmah.dailyTargetPages} pages',
                  style: AppTypography.caption(context),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => context.push('/quran/reader?surah=1&ayah=1'),
                  icon: const Icon(Icons.menu_book),
                  label: Text(isArabic ? 'متابعة قراءة الختمة' : 'Continue Khatmah Reading'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _buildDuaCard({
    required String title,
    required String arabicText,
    required String meaning,
    required BuildContext context,
    required bool isArabic,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 16),
                tooltip: isArabic ? 'نسخ الدعاء' : 'Copy Dua',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: '$arabicText\n$meaning'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isArabic ? 'تم نسخ الدعاء' : 'Dua copied to clipboard'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            arabicText,
            style: const TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: 18,
              height: 2.0,
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 6),
          Text(
            meaning,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
