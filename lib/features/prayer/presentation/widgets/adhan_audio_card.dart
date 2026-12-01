import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/notification_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// Card allowing users to control playback of the built-in famous Adhan recordings
/// across prayer times, with voice selection, per-prayer toggles, and instant test playback.
class AdhanAudioCard extends ConsumerWidget {
  const AdhanAudioCard({super.key});

  static const List<(String, String, String)> _prayers = [
    ('fajr', 'الفجر', 'Fajr'),
    ('dhuhr', 'الظهر', 'Dhuhr'),
    ('asr', 'العصر', 'Asr'),
    ('maghrib', 'المغرب', 'Maghrib'),
    ('isha', 'العشاء', 'Isha'),
  ];

  static const List<(String, String, String, String, String)> _voiceOptions = [
    (
      'makkah',
      'أذان المسجد الحرام بمكة (الشيخ علي ملا)',
      'Masjid al-Haram, Makkah (Ali Mulla)',
      'أذان الحرم المكي الشريف بنغمته الحجازية الخالدة',
      'Iconic Hijazi recitation from Makkah al-Mukarramah',
    ),
    (
      'abdulbasit',
      'أذان الشيخ عبد الباسط عبد الصمد',
      'Sheikh Abdul Basit Abdul Samad',
      'تسجيل خاشع وعذب من تراث إذاعة القرآن الكريم',
      'Legendary revered recitation from Cairo',
    ),
    (
      'alafasy',
      'أذان الشيخ مشاري راشد العفاسي',
      'Sheikh Mishary Rashid Alafasy',
      'تسجيل استوديو نقي ومميز (الكويت)',
      'Iconic crystal-clear Kuwaiti recitation',
    ),
    (
      'refaat',
      'أذان الشيخ محمد رفعت (صوت القاهرة)',
      'Sheikh Muhammad Refaat (Cairo)',
      'أذان الإذاعة المصرية الخالد والمرتبط بالشهر الفضيل',
      'Historic Egyptian Radio broadcast masterpiece',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic =
        Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final adhanAudio = ref.watch(adhanAudioProvider);
    final notifier = ref.read(adhanAudioProvider.notifier);

    final isEnabled = adhanAudio.enabled;
    final currentVoiceKey = adhanAudio.selectedVoice;

    final matchedVoice = _voiceOptions.firstWhere(
      (v) => v.$1 == currentVoiceKey,
      orElse: () => _voiceOptions.first,
    );
    final voiceDisplayName = isArabic ? matchedVoice.$2 : matchedVoice.$3;

    final statusSubtitle = isEnabled
        ? (isArabic
            ? 'مُفعَّل • $voiceDisplayName'
            : 'Enabled • $voiceDisplayName')
        : (isArabic ? 'معطَّل' : 'Disabled');

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderColor: isEnabled
          ? (isDark ? AppColors.gold : AppColors.tealPrimary)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (isEnabled
                          ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                          : (isDark
                              ? AppColors.darkDivider
                              : AppColors.lightDivider))
                      .withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.campaign_rounded,
                  size: 22,
                  color: isEnabled
                      ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'صوت الأذان لمواقيت الصلاة' : 'Prayer Adhan Audio',
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      statusSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(context).copyWith(
                        color: isEnabled
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                        fontWeight:
                            isEnabled ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                key: const Key('adhan_audio_switch'),
                value: isEnabled,
                activeThumbColor:
                    isDark ? AppColors.gold : AppColors.tealPrimary,
                onChanged: (val) {
                  notifier.setEnabled(val);
                },
              ),
            ],
          ),
          if (isEnabled) ...[
            const SizedBox(height: AppSpacing.md),
            // Muezzin Voice Selection
            Text(
              isArabic ? 'اختر صوت المؤذن (مدمج بدون إنترنت):' : 'Select Muezzin (Built-in Offline):',
              style: AppTypography.caption(context).copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 6),
            Column(
              children: _voiceOptions.map((voice) {
                final key = voice.$1;
                final name = isArabic ? voice.$2 : voice.$3;
                final desc = isArabic ? voice.$4 : voice.$5;
                final isSelected = key == currentVoiceKey;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    key: Key('adhan_voice_option_$key'),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    onTap: () => notifier.selectVoice(key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                .withValues(alpha: 0.12)
                            : (isDark
                                ? AppColors.darkSurface
                                : AppColors.lightSurface),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusSm),
                        border: Border.all(
                          color: isSelected
                              ? (isDark
                                  ? AppColors.gold
                                  : AppColors.tealPrimary)
                              : (isDark
                                  ? AppColors.darkDivider
                                  : AppColors.lightDivider),
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: isSelected
                                ? (isDark
                                    ? AppColors.gold
                                    : AppColors.tealPrimary)
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? (isDark
                                            ? AppColors.gold
                                            : AppColors.tealPrimary)
                                        : (isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary),
                                  ),
                                ),
                                Text(
                                  desc,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              isArabic
                  ? 'رفع الأذان تلقائيًا عند دخول وقت الصلوات المحددة:'
                  : 'Play Adhan automatically at the selected prayers:',
              style: AppTypography.caption(context).copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _prayers.map((item) {
                final key = item.$1;
                final nameAr = item.$2;
                final nameEn = item.$3;
                final isSelected = adhanAudio.isPrayerAudioEnabled(key);

                return InkWell(
                  key: Key('adhan_prayer_toggle_$key'),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  onTap: () => notifier.togglePrayer(key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                              .withValues(alpha: 0.15)
                          : (isDark
                              ? AppColors.darkSurface
                              : AppColors.lightSurface),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(
                        color: isSelected
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark
                                ? AppColors.darkDivider
                                : AppColors.lightDivider),
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 15,
                          color: isSelected
                              ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                              : (isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isArabic ? nameAr : nameEn,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? (isDark
                                    ? AppColors.gold
                                    : AppColors.tealPrimary)
                                : (isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('test_adhan_playback_button'),
                onPressed: () async {
                  await notifier.testPlayback();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic
                              ? 'بدأ تشغيل صوت الأذان التجريبي. يمكنك إيقافه فورًا من الإشعار 📢'
                              : 'Adhan test playing. Stop it from notification 📢',
                        ),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(
                  isArabic ? 'تجربة صوت الأذان' : 'Test Adhan Audio',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 14,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
