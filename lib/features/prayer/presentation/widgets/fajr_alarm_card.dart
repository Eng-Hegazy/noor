import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/notification_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// Card and bottom sheet for configuring the high-urgency, dedicated Advanced Fajr Alarm.
class FajrAlarmCard extends ConsumerWidget {
  const FajrAlarmCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic =
        Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alarmConfig = ref.watch(fajrAlarmProvider);
    final notifier = ref.read(fajrAlarmProvider.notifier);

    String statusSubtitle;
    if (!alarmConfig.enabled) {
      statusSubtitle = isArabic ? 'معطل' : 'Disabled';
    } else if (alarmConfig.useCalculatedFajr) {
      if (alarmConfig.leadTimeMinutes == 0) {
        statusSubtitle =
            isArabic ? 'في موعد الأذان تماماً' : 'At exact Fajr time';
      } else {
        statusSubtitle = isArabic
            ? 'قبل أذان الفجر بـ ${alarmConfig.leadTimeMinutes} دقيقة'
            : '${alarmConfig.leadTimeMinutes} min before Fajr';
      }
    } else {
      final hourStr = alarmConfig.manualHour.toString().padLeft(2, '0');
      final minStr = alarmConfig.manualMinute.toString().padLeft(2, '0');
      statusSubtitle = isArabic
          ? 'توقيت يدوي: $hourStr:$minStr'
          : 'Manual time: $hourStr:$minStr';
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderColor: alarmConfig.enabled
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
                  color: (alarmConfig.enabled
                          ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                          : (isDark
                              ? AppColors.darkDivider
                              : AppColors.lightDivider))
                      .withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.alarm_on_rounded,
                  size: 22,
                  color: alarmConfig.enabled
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
                      isArabic ? 'منبه الفجر المتقدم' : 'Advanced Fajr Alarm',
                      style: AppTypography.cardTitle(context).copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      statusSubtitle,
                      style: AppTypography.caption(context).copyWith(
                        color: alarmConfig.enabled
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                        fontWeight: alarmConfig.enabled
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: alarmConfig.enabled,
                activeThumbColor:
                    isDark ? AppColors.gold : AppColors.tealPrimary,
                onChanged: (val) {
                  notifier.setEnabled(val);
                },
              ),
            ],
          ),
          if (alarmConfig.enabled && !alarmConfig.canScheduleExact) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'إذن التنبيه الدقيق غير متاح — قد يتأخر المنبه بسبب توفير الطاقة.'
                          : 'Exact alarm permission not granted — alarm may be delayed by battery optimization.',
                      style:
                          AppTypography.caption(context).copyWith(fontSize: 11),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await notifier.requestExactAlarmsPermission();
                    },
                    child: Text(
                      isArabic ? 'منح الإذن' : 'Enable',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showAlarmSettingsSheet(context, ref),
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    minimumSize: Size.zero,
                  ),
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: Text(
                    isArabic ? 'إعدادات المنبه' : 'Configure',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await notifier.testAlarm();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic
                              ? 'بدأ صوت المنبه الحقيقي. أوقفه من الإشعار ⏰'
                              : 'Real alarm started. Stop it from its notification ⏰',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  minimumSize: Size.zero,
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: Text(
                  isArabic ? 'تجربة الصوت' : 'Test Sound',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAlarmSettingsSheet(BuildContext context, WidgetRef ref) {
    final isArabic =
        Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final config = ref.watch(fajrAlarmProvider);
            final notifier = ref.read(fajrAlarmProvider.notifier);

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkDivider
                              : AppColors.lightDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isArabic
                              ? 'إعدادات منبه الفجر المتقدم'
                              : 'Fajr Alarm Settings',
                          style: AppTypography.cardTitle(context).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    const Divider(),

                    // Enabled toggle
                    SwitchListTile.adaptive(
                      title: Text(
                        isArabic ? 'تفعيل منبه الفجر' : 'Enable Fajr Alarm',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        isArabic
                            ? 'تشغيل منبه ذي أولوية قصوى للاستيقاظ لصلاة الفجر'
                            : 'High priority alarm designed to wake you up',
                        style: AppTypography.caption(context),
                      ),
                      value: config.enabled,
                      activeThumbColor:
                          isDark ? AppColors.gold : AppColors.tealPrimary,
                      onChanged: (val) => notifier.setEnabled(val),
                    ),
                    const SizedBox(height: 12),

                    // Mode selection
                    Text(
                      isArabic ? 'توقيت المنبه' : 'Alarm Timing',
                      style: AppTypography.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ListTile(
                      leading: Icon(
                        config.useCalculatedFajr
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: config.useCalculatedFajr
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : null,
                      ),
                      title: Text(
                        isArabic
                            ? 'حساب تلقائي حسب موعد الأذان'
                            : 'Calculated relative to local Fajr',
                      ),
                      onTap: () => notifier.setUseCalculatedFajr(true),
                    ),

                    if (config.useCalculatedFajr) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          isArabic
                              ? 'وقت التنبيه قبل الأذان:'
                              : 'Alert lead time before Fajr:',
                          style: AppTypography.caption(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [0, 10, 15, 20, 30, 45].map((lead) {
                            final isSelected = config.leadTimeMinutes == lead;
                            final label = lead == 0
                                ? (isArabic ? 'في الموعد' : 'At Fajr')
                                : (isArabic ? '$lead دقيقة' : '$lead min');
                            return ChoiceChip(
                              label: Text(label),
                              selected: isSelected,
                              selectedColor: isDark
                                  ? AppColors.gold
                                  : AppColors.tealPrimary,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : (isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary),
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              onSelected: (_) =>
                                  notifier.setLeadTimeMinutes(lead),
                            );
                          }).toList(),
                        ),
                      ),
                    ],

                    ListTile(
                      leading: Icon(
                        !config.useCalculatedFajr
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: !config.useCalculatedFajr
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : null,
                      ),
                      title: Text(
                        isArabic ? 'توقيت يدوي ثابت' : 'Fixed manual time',
                      ),
                      onTap: () => notifier.setUseCalculatedFajr(false),
                    ),

                    if (!config.useCalculatedFajr) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: sheetContext,
                              initialTime: TimeOfDay(
                                hour: config.manualHour,
                                minute: config.manualMinute,
                              ),
                            );
                            if (time != null) {
                              await notifier.setManualTime(
                                time.hour,
                                time.minute,
                              );
                            }
                          },
                          icon: const Icon(Icons.access_time),
                          label: Text(
                            isArabic
                                ? 'تحديد الوقت: ${config.manualHour.toString().padLeft(2, '0')}:${config.manualMinute.toString().padLeft(2, '0')}'
                                : 'Select Time: ${config.manualHour.toString().padLeft(2, '0')}:${config.manualMinute.toString().padLeft(2, '0')}',
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),
                    const Divider(),

                    // Sound & Vibration
                    SwitchListTile.adaptive(
                      title: Text(isArabic ? 'صوت التنبيه' : 'Alarm Sound'),
                      value: config.playSound,
                      activeThumbColor:
                          isDark ? AppColors.gold : AppColors.tealPrimary,
                      onChanged: (val) => notifier.setSound(val),
                    ),
                    if (config.playSound) ...[
                      // ignore: deprecated_member_use
                      RadioListTile<String>(
                        dense: true,
                        value: 'system',
                        // ignore: deprecated_member_use
                        groupValue: config.alarmSoundChoice,
                        title: Text(
                          isArabic ? 'نغمة منبه الهاتف' : 'Phone alarm tone',
                        ),
                        // ignore: deprecated_member_use
                        onChanged: (_) =>
                            notifier.setAlarmSoundChoice('system'),
                      ),
                      if (config.alarmSoundChoice == 'system')
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 56,
                            end: 16,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: () async {
                                await notifier.chooseSystemAlarmSound();
                              },
                              icon: const Icon(Icons.music_note_rounded),
                              label: Text(
                                isArabic
                                    ? 'اختيار نغمة الهاتف'
                                    : 'Choose phone tone',
                              ),
                            ),
                          ),
                        ),
                    ],
                    SwitchListTile.adaptive(
                      title: Text(isArabic ? 'الاهتزاز' : 'Vibration'),
                      value: config.enableVibration,
                      activeThumbColor:
                          isDark ? AppColors.gold : AppColors.tealPrimary,
                      onChanged: (val) => notifier.setVibration(val),
                    ),
                    const SizedBox(height: 12),
                    const Divider(),

                    // Snooze Duration
                    Text(
                      isArabic ? 'مدة الغفوة' : 'Snooze Duration',
                      style: AppTypography.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [5, 10, 15, 20].map((snooze) {
                          final isSelected = config.snoozeMinutes == snooze;
                          final label = isArabic
                              ? '$snooze ${snooze <= 10 ? 'دقائق' : 'دقيقة'}'
                              : '$snooze min';
                          return ChoiceChip(
                            label: Text(label),
                            selected: isSelected,
                            selectedColor: isDark
                                ? AppColors.gold
                                : AppColors.tealPrimary,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary),
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            onSelected: (_) =>
                                notifier.setSnoozeMinutes(snooze),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isDark ? AppColors.gold : AppColors.tealPrimary,
                          foregroundColor: isDark ? Colors.black : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () async {
                          await notifier.testAlarm();
                          if (sheetContext.mounted) {
                            ScaffoldMessenger.of(sheetContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isArabic
                                      ? 'بدأ صوت المنبه الحقيقي'
                                      : 'Real alarm sound started',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.volume_up_rounded),
                        label: Text(
                          isArabic
                              ? 'تجربة صوت المنبه والاهتزاز الآن'
                              : 'Test Alarm Now',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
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
}
