import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/providers/calendar_providers.dart';
import '../../../../core/providers/notification_providers.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/repositories/family_profiles_repository.dart';
import '../../../../services/backup/backup_file_service.dart';
import '../../../../services/backup/backup_restore_service.dart';
import '../../../../core/utils/perf_tracker.dart';

/// The production Settings screen for NOOR.
///
/// Features:
/// 1. Appearance / Theme selection (Light, Dark, System) - persisted to SQLite & live app update
/// 2. Language switching (English, Arabic) - persisted to SQLite & live app update
/// 3. Prayer calculation method & jurisprudence selection - persisted to SQLite with localized titles
/// 4. Explicit Content & Typography Licensing (Tanzil CC BY 3.0, bundled Amiri OFL 1.1)
/// 5. Privacy & Sadaqah Jariyah pledge
class SettingsHomeScreen extends ConsumerWidget {
  const SettingsHomeScreen({super.key});

  static String _methodDisplayName(String key, bool isArabic) {
    switch (key) {
      case 'egyptian':
        return isArabic ? 'الهيئة المصرية العامة للمساحة' : 'Egyptian General Authority of Survey';
      case 'umm_al_qura':
        return isArabic ? 'جامعة أم القرى بمكة المكرمة' : 'Umm al-Qura University, Makkah';
      case 'karachi':
        return isArabic ? 'جامعة العلوم الإسلامية بكراتشي' : 'University of Islamic Sciences, Karachi';
      case 'north_america':
        return isArabic ? 'أمريكا الشمالية (ISNA)' : 'North America (ISNA)';
      case 'dubai':
        return isArabic ? 'دبي' : 'Dubai';
      case 'turkiye':
        return isArabic ? 'الشؤون الدينية التركية (Diyanet)' : 'Turkiye (Diyanet)';
      case 'muslim_world_league':
      default:
        return isArabic ? 'رابطة العالم الإسلامي' : 'Muslim World League';
    }
  }

  void _showMethodDialog(BuildContext context, WidgetRef ref, String currentMethod, bool isArabic) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final methods = [
      ('muslim_world_league', isArabic ? 'رابطة العالم الإسلامي' : 'Muslim World League'),
      ('egyptian', isArabic ? 'الهيئة المصرية العامة للمساحة' : 'Egyptian General Authority of Survey'),
      ('umm_al_qura', isArabic ? 'جامعة أم القرى بمكة المكرمة' : 'Umm al-Qura University, Makkah'),
      ('karachi', isArabic ? 'جامعة العلوم الإسلامية بكراتشي' : 'University of Islamic Sciences, Karachi'),
      ('north_america', isArabic ? 'أمريكا الشمالية (ISNA)' : 'North America (ISNA)'),
      ('dubai', isArabic ? 'دبي' : 'Dubai'),
      ('turkiye', isArabic ? 'الشؤون الدينية التركية (Diyanet)' : 'Turkiye (Diyanet)'),
    ];

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text(isArabic ? 'طريقة الحساب' : 'Calculation Method'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: methods.map((m) {
                final isSelected = currentMethod == m.$1;
                return ListTile(
                  title: Text(m.$2),
                  trailing: isSelected
                      ? Icon(Icons.check, color: isDark ? AppColors.gold : AppColors.tealPrimary)
                      : null,
                  onTap: () {
                    ref.read(appSettingsProvider.notifier).setCalculationMethod(m.$1);
                    Navigator.pop(dialogContext);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  void _showMadhhabDialog(BuildContext context, WidgetRef ref, String currentMadhhab, bool isArabic) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text(isArabic ? 'مذهب صلاة العصر' : 'Asr Madhhab'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  isArabic
                      ? 'الجمهور (الشافعي / المالكي / الحنبلي)'
                      : 'Shafi`i / Maliki / Hanbali (Standard)',
                ),
                subtitle: Text(
                  isArabic ? 'طول ظل الشيء مثله (1x)' : 'Shadow length factor 1x',
                ),
                trailing: currentMadhhab == 'shafi'
                    ? Icon(Icons.check, color: isDark ? AppColors.gold : AppColors.tealPrimary)
                    : null,
                onTap: () {
                  ref.read(appSettingsProvider.notifier).setMadhhab('shafi');
                  Navigator.pop(dialogContext);
                },
              ),
              ListTile(
                title: Text(isArabic ? 'الحنفي' : 'Hanafi'),
                subtitle: Text(
                  isArabic ? 'طول ظل الشيء مثليه (2x)' : 'Shadow length factor 2x',
                ),
                trailing: currentMadhhab == 'hanafi'
                    ? Icon(Icons.check, color: isDark ? AppColors.gold : AppColors.tealPrimary)
                    : null,
                onTap: () {
                  ref.read(appSettingsProvider.notifier).setMadhhab('hanafi');
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showCrescentAdjustmentDialog(
    BuildContext context,
    WidgetRef ref,
    int currentAdjustment,
    bool isArabic,
  ) async {
    PerfTracker.start('OpenCrescentDialog');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          PerfTracker.finish('OpenCrescentDialog', 'DialogUsable');
        });
        return AlertDialog(
          title: Text(isArabic ? 'تعديل رؤية الهلال' : 'Crescent Sighting Adjustment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isArabic
                    ? 'يتيح لك هذا الخيار تقديم أو تأخير التقويم الهجري بيوم أو يومين لتطابق ثبوت رؤية الهلال في بلدك.'
                    : 'Adjust the Hijri calendar by +/- 1-2 days to match your verified local moon sighting.',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              ...[-2, -1, 0, 1, 2].map((days) {
                final isSelected = days == currentAdjustment;
                String label;
                if (days == 0) {
                  label = isArabic ? '0 (الحساب الفلكي القياسي)' : '0 (Standard Tabular)';
                } else if (days > 0) {
                  label = isArabic ? '+$days (تقديم يوم${days > 1 ? "ين" : ""})' : '+$days day(s)';
                } else {
                  label = isArabic ? '$days (تأخير يوم${days < -1 ? "ين" : ""})' : '$days day(s)';
                }
                return ListTile(
                  title: Text(label),
                  trailing: isSelected
                      ? Icon(Icons.check, color: isDark ? AppColors.gold : AppColors.tealPrimary)
                      : null,
                  onTap: () {
                    ref.read(crescentAdjustmentProvider.notifier).setAdjustment(days);
                    Navigator.pop(dialogContext);
                  },
                );
              }),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showFamilyProfilesDialog(BuildContext context, WidgetRef ref, bool isArabic) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => Consumer(
        builder: (ctx, watchRef, _) {
          final profiles = watchRef.watch(familyProfilesProvider);
          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            title: Text(isArabic ? 'الملفات العائلية المستقلة' : 'Family Profiles'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isArabic
                          ? 'إدارة أسماء أفراد العائلة على هذا الجهاز.\n(تنبيه: سجلات العبادة والإشارات مشتركة حالياً؛ الفصل المستقل لكل ملف قيد التطوير للحفاظ على سلامة البيانات).'
                          : 'Manage family member profiles on this device.\n(Note: Worship logs and bookmarks are currently shared on this device; per-profile data partitioning is planned for a future update).',
                      style: AppTypography.bodySmall(ctx),
                    ),
                    const SizedBox(height: 12),
                    ...profiles.map((p) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: p.isCurrent
                              ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                              : (isDark ? AppColors.darkSurfaceSubtle : Colors.grey.shade300),
                          child: Icon(
                            Icons.person,
                            color: p.isCurrent
                                ? Colors.white
                                : (isDark ? Colors.grey : Colors.black54),
                            size: 20,
                          ),
                        ),
                        title: Text(
                          p.name,
                          style: TextStyle(
                            fontWeight: p.isCurrent ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (p.isCurrent)
                              Icon(
                                Icons.check_circle,
                                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                              ),
                            if (!p.isCurrent && profiles.length > 1)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                                tooltip: isArabic ? 'حذف' : 'Delete',
                                onPressed: () {
                                  watchRef.read(familyProfilesProvider.notifier).remove(p.id);
                                },
                              ),
                          ],
                        ),
                        onTap: () {
                          if (!p.isCurrent) {
                            watchRef.read(familyProfilesProvider.notifier).select(p.id);
                          }
                        },
                      );
                    }),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: textController,
                            decoration: InputDecoration(
                              hintText: isArabic ? 'اسم الملف الجديد...' : 'New profile name...',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            final name = textController.text.trim();
                            if (name.isNotEmpty) {
                              watchRef.read(familyProfilesProvider.notifier).add(name);
                              textController.clear();
                            }
                          },
                          child: Text(isArabic ? 'إضافة' : 'Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: Text(isArabic ? 'تم' : 'Done'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showExportDialog(BuildContext context, WidgetRef ref, bool isArabic) async {
    final service = ref.read(backupRestoreServiceProvider);
    final fileService = ref.read(backupFileServiceProvider);
    final String json;
    try {
      json = await service.exportBackupJson();
    } on RecoveryRequiredException catch (e) {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(isArabic ? 'الاستعادة مطلوبة' : 'Recovery Required'),
          content: Text(
            isArabic
                ? 'لا يمكن تصدير البيانات لأن هناك عملية استعادة معلقة غير مكتملة (${e.result.status.name}).'
                : 'Cannot export data because pending restore recovery is unresolved (${e.result.status.name}).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(isArabic ? 'حسناً' : 'OK'),
            ),
          ],
        ),
      );
      return;
    }
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isArabic ? 'تصدير نسخة احتياطية' : 'Export Data Backup'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'تم تجهيز بياناتك محلياً بتنسيق JSON آمن (الإصدار 2) يشمل الإشارات المرجعية، ورد العبادة، التسبيح، خواطر القرآن، العادات، سجل الصيام، قضاء الصلوات، الأماكن، المساجد، والملفات العائلية.'
                      : 'Your personal data has been exported locally into an offline JSON backup (v2) including bookmarks, worship logs, tasbeeh counters, Quran notes, personal habits, fasting records, qada prayers, saved places, mosque iqamas, and family profiles.',
                ),
                const SizedBox(height: 12),
                Text(
                  isArabic
                      ? 'يمكنك حفظ ملف النسخة الاحتياطية مباشرة على جهازك أو نسخ النص للحافظة لنقله بأمان.'
                      : 'You can save the backup file directly to your device storage or copy the JSON text.',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(isArabic ? 'إغلاق' : 'Close'),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.copy, size: 16),
              label: Text(isArabic ? 'نسخ للحافظة' : 'Copy JSON'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: json));
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isArabic
                          ? 'تم نسخ بيانات النسخة الاحتياطية إلى الحافظة بنجاح'
                          : 'Backup JSON copied to clipboard successfully',
                    ),
                  ),
                );
              },
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.save_alt_rounded, size: 16),
              label: Text(isArabic ? 'حفظ كملف' : 'Save as File'),
              onPressed: () async {
                Navigator.pop(dialogContext);
                try {
                  final safUri = await fileService.exportViaSystemPicker();
                  if (safUri != null) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isArabic
                                ? 'تم حفظ ملف النسخة الاحتياطية بنجاح عبر مدير الملفات'
                                : 'Backup file saved successfully via document manager',
                          ),
                        ),
                      );
                    }
                    return;
                  }

                  // Fallback: save to app documents backup folder
                  final savedFile = await fileService.exportToFile();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic
                              ? 'تم حفظ النسخة الاحتياطية محلياً: ${savedFile.path.split(Platform.pathSeparator).last}'
                              : 'Saved backup file: ${savedFile.path.split(Platform.pathSeparator).last}',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic ? 'تعذر حفظ الملف: $e' : 'Failed to save file: $e',
                        ),
                      ),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showRestoreDialog(BuildContext context, WidgetRef ref, bool isArabic) async {
    final controller = TextEditingController();
    final fileService = ref.read(backupFileServiceProvider);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isArabic ? 'استعادة نسخة احتياطية' : 'Restore Data Backup'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'يمكنك استيراد ملف النسخة الاحتياطية (.json) مباشرة أو لصق النص أدناه. تدعم الاستعادة كلاً من الإصدارين الأول والثاني، وتدمج البيانات بأمان دون حذف سجلاتك الحالية.'
                      : 'You can select a backup .json file or paste the backup JSON below. Supports both v1 and v2 backups, safely merging your data without removing existing records.',
                ),
                const SizedBox(height: 12),
                Center(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.file_open_outlined, size: 18),
                    label: Text(isArabic ? 'اختيار ملف نسخة احتياطية' : 'Select Backup File'),
                    onPressed: () async {
                      try {
                        final pickedJson = await fileService.pickJsonViaSystemPicker();
                        if (pickedJson != null && pickedJson.trim().isNotEmpty) {
                          controller.text = pickedJson.trim();
                          return;
                        }

                        // Fallback: inspect local backup directory
                        final localBackups = await fileService.listLocalBackups();
                        if (localBackups.isNotEmpty) {
                          final newest = localBackups.first;
                          final content = await newest.readAsString();
                          controller.text = content;
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isArabic
                                      ? 'تم تحميل أحدث نسخة احتياطية محلية: ${newest.path.split(Platform.pathSeparator).last}'
                                      : 'Loaded newest local backup: ${newest.path.split(Platform.pathSeparator).last}',
                                ),
                              ),
                            );
                          }
                        } else {
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isArabic
                                      ? 'لم يتم العثور على نسخ احتياطية محفوظة محلياً'
                                      : 'No local backups found on device',
                                ),
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                isArabic ? 'تعذر قراءة الملف: $e' : 'Failed to read file: $e',
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: '{"format": "noor_backup", ...}',
                    border: OutlineInputBorder(),
                    hintStyle: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) return;

                final service = ref.read(backupRestoreServiceProvider);
                final BackupRestoreResult res;
                try {
                  res = await service.restoreBackupJson(text);
                } on RecoveryRequiredException catch (e) {
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                  if (!context.mounted) return;
                  await showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(isArabic ? 'الاستعادة مطلوبة' : 'Recovery Required'),
                      content: Text(
                        isArabic
                            ? 'لا يمكن استعادة البيانات لأن هناك عملية استعادة سابقة معلقة (${e.result.status.name}).'
                            : 'Cannot restore backup because a prior restore recovery is unresolved (${e.result.status.name}).',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(isArabic ? 'حسناً' : 'OK'),
                        ),
                      ],
                    ),
                  );
                  return;
                }

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                if (context.mounted) {
                  if (res.success) {
                    final items = <String>[];
                    if (res.bookmarksCount > 0) {
                      items.add(isArabic ? '${res.bookmarksCount} إشارة' : '${res.bookmarksCount} bookmarks');
                    }
                    if (res.tasbeehCount > 0) {
                      items.add(isArabic ? '${res.tasbeehCount} تسبيح' : '${res.tasbeehCount} tasbeeh');
                    }
                    if (res.worshipRecordsCount > 0) {
                      items.add(isArabic ? '${res.worshipRecordsCount} سجل ورد' : '${res.worshipRecordsCount} worship logs');
                    }
                    if (res.notesCount > 0) {
                      items.add(isArabic ? '${res.notesCount} خاطرة' : '${res.notesCount} notes');
                    }
                    if (res.habitsCount > 0) {
                      items.add(isArabic ? '${res.habitsCount} عادة' : '${res.habitsCount} habits');
                    }
                    if (res.fastingCount > 0) {
                      items.add(isArabic ? '${res.fastingCount} صيام' : '${res.fastingCount} fasting');
                    }
                    if (res.qadaCount > 0) {
                      items.add(isArabic ? '${res.qadaCount} قضاء' : '${res.qadaCount} qada');
                    }
                    if (res.savedPlacesCount > 0) {
                      items.add(isArabic ? '${res.savedPlacesCount} مكان' : '${res.savedPlacesCount} places');
                    }
                    if (res.mosqueProfilesCount > 0) {
                      items.add(isArabic ? '${res.mosqueProfilesCount} مسجد' : '${res.mosqueProfilesCount} mosques');
                    }
                    final summary = items.isNotEmpty
                        ? items.join(isArabic ? '، ' : ', ')
                        : (isArabic ? 'تم تحديث الإعدادات' : 'settings updated');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isArabic
                              ? 'تمت الاستعادة بنجاح: $summary'
                              : 'Restored successfully: $summary',
                        ),
                      ),
                    );
                  } else {
                    await showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(isArabic ? 'فشلت الاستعادة' : 'Restore Failed'),
                        content: Text(res.errorMessage ?? (isArabic ? 'خطأ غير معروف' : 'Unknown error')),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(isArabic ? 'حسناً' : 'OK'),
                          ),
                        ],
                      ),
                    );
                  }
                }
              },
              child: Text(isArabic ? 'استعادة' : 'Restore'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final settings = ref.watch(appSettingsProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      PerfTracker.finish('HomeToSettings', 'SettingsScreenUsable');
      PerfTracker.finish('OpenSettings', 'SettingsScreenUsable');
    });

    final sections = <WidgetBuilder>[
      // Section: Language
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(isArabic ? 'اللغة' : 'Language / اللغة', context),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  settings.languageCode == 'ar' ? 'العربية' : 'English',
                  style: AppTypography.titleMedium(context),
                ),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ar', label: Text('العربية')),
                  ],
                  selected: {settings.languageCode},
                  onSelectionChanged: (val) {
                    ref.read(appSettingsProvider.notifier).setLanguage(val.first);
                  },
                ),
              ],
            ),
          ),
        ],
      ),

      // Section: Appearance
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(isArabic ? 'المظهر' : 'Appearance', context),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isArabic ? 'النمط' : 'Theme',
                  style: AppTypography.titleMedium(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'system',
                      icon: const Icon(Icons.brightness_auto, size: 16),
                      label: Text(isArabic ? 'تلقائي' : 'System'),
                    ),
                    ButtonSegment(
                      value: 'light',
                      icon: const Icon(Icons.light_mode, size: 16),
                      label: Text(isArabic ? 'فاتح' : 'Light'),
                    ),
                    ButtonSegment(
                      value: 'dark',
                      icon: const Icon(Icons.dark_mode, size: 16),
                      label: Text(isArabic ? 'داكن' : 'Dark'),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (val) {
                    ref.read(appSettingsProvider.notifier).setThemeMode(val.first);
                  },
                ),
              ],
            ),
          ),
        ],
      ),

      // Section: Family Profiles
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(
            isArabic ? 'الملفات العائلية المستقلة' : 'Family Profiles',
            context,
          ),
          Consumer(
            builder: (context, ref, _) {
              final profiles = ref.watch(familyProfilesProvider);
              final active = profiles.firstWhere((p) => p.isCurrent, orElse: () => profiles.first);
              return AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                    child: const Icon(Icons.people_outline, color: Colors.white, size: 20),
                  ),
                  title: Text(
                    isArabic ? 'الملف النشط: ${active.name}' : 'Active Profile: ${active.name}',
                    style: AppTypography.bodyMedium(context).copyWith(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    isArabic
                        ? '${profiles.length} ملف(ات) محفوظة محلياً • مشاركة البيانات حالياً'
                        : '${profiles.length} local profile(s) • Shared device data',
                    style: AppTypography.caption(context),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showFamilyProfilesDialog(context, ref, isArabic),
                ),
              );
            },
          ),
        ],
      ),

      // Section: Prayer & Jurisprudence
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(
            isArabic ? 'مواقيت الصلاة والفقه' : 'Prayer Calculation & Jurisprudence',
            context,
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.prayerCalculationMethod),
                  subtitle: Text(
                    isArabic
                        ? _methodDisplayName(settings.calculationMethod, true)
                        : settings.calculationMethod.replaceAll('_', ' ').toUpperCase(),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMethodDialog(context, ref, settings.calculationMethod, isArabic),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.prayerMadhhab),
                  subtitle: Text(
                    settings.madhhab == 'hanafi'
                        ? (isArabic ? 'الحنفي (2x)' : 'Hanafi (2x)')
                        : (isArabic ? 'الجمهور: الشافعي والمالكي والحنبلي (1x)' : 'Shafi / Hanbali / Maliki (1x)'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMadhhabDialog(context, ref, settings.madhhab, isArabic),
                ),
                const Divider(height: 1),
                Consumer(
                  builder: (context, ref, _) {
                    final crescentAdj = ref.watch(crescentAdjustmentProvider);
                    final String adjText;
                    if (crescentAdj == 0) {
                      adjText = isArabic ? '0 (الحساب الفلكي القياسي)' : '0 (Standard Tabular)';
                    } else if (crescentAdj > 0) {
                      adjText = isArabic ? '+$crescentAdj يوم' : '+$crescentAdj day(s)';
                    } else {
                      adjText = isArabic ? '$crescentAdj يوم' : '$crescentAdj day(s)';
                    }
                    return ListTile(
                      title: Text(isArabic ? 'تعديل رؤية الهلال (التقويم الهجري)' : 'Crescent Sighting Adjustment'),
                      subtitle: Text(adjText),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showCrescentAdjustmentDialog(context, ref, crescentAdj, isArabic),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.mosque_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'ملف المسجد وإقامة الصلاة' : 'Mosque Profile & Iqamah Offsets'),
                  subtitle: Text(
                    isArabic
                        ? 'ضبط إزاحة الإقامة لكل صلاة لتنبيهات دقيقة'
                        : 'Configure local mosque iqamah countdowns and offsets',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/mosque'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.calendar_month_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'جدول مواقيت الصلاة الشهري' : 'Monthly Prayer Timetable'),
                  subtitle: Text(
                    isArabic
                        ? 'عرض ومشاركة مواقيت الصلاة لكامل الشهر'
                        : 'View and export full-month prayer timetable',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/prayer-timetable'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.history_toggle_off_rounded,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'سجل قضاء الصلوات الفائتة' : 'Missed Prayers (Qada) Tracker'),
                  subtitle: Text(
                    isArabic
                        ? 'متابعة وإحصاء قضاء الفوائت من الصلوات'
                        : 'Track and manage completed make-up prayers',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/qada'),
                ),
              ],
            ),
          ),
        ],
      ),

      // Section: Notifications & Alarms Reliability
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(
            isArabic ? 'التنبيهات وموثوقية المنبه' : 'Notifications & Alarm Reliability',
            context,
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Consumer(
                  builder: (context, ref, _) {
                    final notifState = ref.watch(notificationPreferencesProvider);
                    final notifService = ref.read(notificationServiceProvider);
                    return ListTile(
                      leading: Icon(
                        notifState.canScheduleExact
                            ? Icons.alarm_on_rounded
                            : Icons.warning_amber_rounded,
                        color: notifState.canScheduleExact
                            ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                            : Colors.amber,
                      ),
                      title: Text(
                        isArabic
                            ? 'إذن التنبيه الدقيق (Android 12+)'
                            : 'Exact Alarms Permission (Android 12+)',
                      ),
                      subtitle: Text(
                        notifState.canScheduleExact
                            ? (isArabic
                                ? 'مفعل — تعمل التنبيهات في موعدها الدقيق'
                                : 'Granted — alarms fire at exact prayer times')
                            : (isArabic
                                ? 'غير مفعل — قد تتأخر التنبيهات بسبب توفير الطاقة'
                                : 'Disabled — alarms may be delayed by battery saver'),
                      ),
                      trailing: notifState.canScheduleExact
                          ? null
                          : TextButton(
                              onPressed: () async {
                                await notifService.requestExactAlarmsPermission();
                                await ref
                                    .read(notificationPreferencesProvider.notifier)
                                    .syncSchedule();
                              },
                              child: Text(isArabic ? 'منح الإذن' : 'Grant'),
                            ),
                    );
                  },
                ),
                const Divider(height: 1),
                Consumer(
                  builder: (context, ref, _) {
                    final diagAsync = ref.watch(alarmDiagnosticsProvider);
                    return ListTile(
                      leading: Icon(
                        Icons.sync_rounded,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      ),
                      title: Text(
                        isArabic
                            ? 'تشخيص المنبهات وإعادة الجدولة'
                            : 'Alarm Diagnostics & Rescheduling',
                      ),
                      subtitle: diagAsync.when(
                        data: (diag) => Text(
                          isArabic
                              ? 'المنبهات المجدولة: ${diag.activeScheduledCount} • النطاق الزمني: ${diag.timezoneId}'
                              : 'Scheduled alarms: ${diag.activeScheduledCount} • Timezone: ${diag.timezoneId}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        loading: () => Text(
                          isArabic ? 'جاري الفحص...' : 'Checking diagnostics...',
                          style: const TextStyle(fontSize: 12),
                        ),
                        error: (_, __) => Text(
                          isArabic ? 'تعذر جلب التشخيص' : 'Diagnostics unavailable',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      trailing: TextButton.icon(
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: Text(isArabic ? 'تحديث' : 'Reschedule'),
                        onPressed: () async {
                          await ref
                              .read(notificationPreferencesProvider.notifier)
                              .rescheduleAllAlarms();
                          ref.invalidate(alarmDiagnosticsProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isArabic
                                      ? 'تمت إعادة جدولة جميع المنبهات بنجاح لـ 7 أيام'
                                      : 'All alarms successfully rescheduled for 7 days',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),

      // Section: Quran Audio & Downloads
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(
            isArabic ? 'التلاوات الصوتية والتنزيلات' : 'Quran Recitations & Audio',
            context,
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.record_voice_over_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'إدارة القراء والتلاوات المحملة' : 'Manage Reciters & Audio Downloads'),
                  subtitle: Text(
                    isArabic
                        ? 'اختيار القارئ، تنزيل السور للاستماع بدون إنترنت، وإدارة مساحة التخزين'
                        : 'Choose reciter, download surahs for offline listening, and manage storage',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/reciters'),
                ),
              ],
            ),
          ),
        ],
      ),

      // Section: Data Safety & Offline Backup
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(
            isArabic ? 'النسخ الاحتياطي والأمان' : 'Data Safety & Offline Backup',
            context,
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.file_upload_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'تصدير نسخة احتياطية' : 'Export Data Backup'),
                  subtitle: Text(
                    isArabic
                        ? 'تصدير آمن للإشارات والورد والتسبيح بتنسيق JSON محلي'
                        : 'Export bookmarks, worship logs, and tasbeeh to local JSON',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showExportDialog(context, ref, isArabic),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.file_download_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'استعادة نسخة احتياطية' : 'Restore Data Backup'),
                  subtitle: Text(
                    isArabic
                        ? 'استعادة تجميعية آمنة مع الحفاظ على بياناتك الحالية'
                        : 'Atomic merge restoration preserving existing device data',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showRestoreDialog(context, ref, isArabic),
                ),
              ],
            ),
          ),
        ],
      ),

      // Section: Islamic Reference & Guides
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(
            isArabic ? 'المكتبة والدلائل الشرعية' : 'Islamic Guides & Reference',
            context,
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.auto_awesome_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'أسماء الله الحسنى ومعانيها' : '99 Names of Allah & Meanings'),
                  subtitle: Text(
                    isArabic
                        ? 'الأسماء الحسنى كاملة مع المعاني والشواهد القرآنية ومحرك بحث'
                        : 'Complete Names with meanings, Quranic verses, and search',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/names-of-allah'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.accessibility_new_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'دليل صفة الوضوء والصلاة' : 'Wudu & Prayer Step-by-Step'),
                  subtitle: Text(
                    isArabic
                        ? 'شرح مصور ومفصل لأركان وسنن الطهارة والصلاة من الصحيحين'
                        : 'Authentic illustrated guide to Wudu and Salah according to Bukhari & Muslim',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/prayer-guide'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.mosque_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'دليل الحج والعمرة التفاعلي' : 'Hajj & Umrah Interactive Guide'),
                  subtitle: Text(
                    isArabic
                        ? 'خطوات ومناسك العمرة والحج مع قائمة متابعة تفاعلية دون اتصال'
                        : 'Step-by-step rituals with offline interactive progress checklist',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/hajj-umrah'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.spellcheck,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(isArabic ? 'الحروف العربية والتجويد' : 'Arabic Alphabet & Tajweed Primer'),
                  subtitle: Text(
                    isArabic
                        ? 'مخارج الحروف وصورها وأحكام النون والميم والمد والقلقلة'
                        : 'Articulation points, letter forms, and core Tajweed rules',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/alphabet'),
                ),
              ],
            ),
          ),
        ],
      ),

      // Section: Content Integrity & Legal Licensing
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(l10n.contentAndLicensing, context),
          AppCard(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Tanzil Project (CC BY 3.0)',
                        style: AppTypography.titleMedium(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'النص القرآني برواية حفص عن عاصم محفوظ حرفياً من مشروع تنزيل (https://tanzil.net) بموجب رخصة المشاع الإبداعي 3.0 (CC BY 3.0). حقوق النشر © 2007-2024 مشروع تنزيل. النص القرآني غير قابل للتعديل.'
                      : 'Holy Quran Arabic text in Hafs recitation sourced from Tanzil Project (https://tanzil.net) under Creative Commons Attribution 3.0 (CC BY 3.0). Copyright © 2007-2024 Tanzil Project. Preserved verbatim without modification.',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'The Clear Quran (Talal Itani, CC BY-ND 4.0)',
                        style: AppTypography.titleMedium(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'ترجمة معاني القرآن الكريم بقلم طلال عيتاني، طبعة لفظ الجلالة (Clear Quran - Allah Edition). منشورة برخصة المشاع الإبداعي CC BY-ND 4.0 مع منحة صريحة تبيح الاستخدام التجاري والتوزيع والتحويل الحر دون تعديل للألفاظ. النسبة المعتمدة: "Translation by Talal Itani, ClearQuran.com". المصدر: ClearQuran.com.'
                      : 'The Clear Quran (Allah Edition) translated by Talal Itani. Released under Creative Commons Attribution-NoDerivatives 4.0 International (CC BY-ND 4.0) with explicit rights holder commercial waiver: "Translation by Talal Itani, ClearQuran.com." Verbatim text preserved. Sourced from ClearQuran.com.',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        isArabic ? 'موسوعة الأحاديث النبوية (HadeethEnc / مركز رواد)' : 'HadeethEnc & Rowwad Translation Center',
                        style: AppTypography.titleMedium(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'ترجمة وشروح الأربعين النووية والأذكار النبوية الموثقة من مركز رواد الترجمة وموسوعة الأحاديث النبوية (HadeethEnc.com) بموجب شروط الترخيص المفتوح السبعة مع الاحتفاظ الكامل بالشرح والتخريج والفوائد.'
                      : 'Translations and commentary for Forty Hadith and authentic Prophetic supplications published by Rowwad Translation Center (HadeethEnc.com) under open republication terms strictly preserving complete scholarly commentary and takhrij.',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.font_download_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Amiri Quran Typeface (SIL OFL 1.1)',
                        style: AppTypography.titleMedium(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'ملفات الخطوط (AmiriQuran-Regular و Amiri-Regular و Amiri-Bold) مدمجة بالكامل دون اتصال تحت رخصة الخط المفتوح SIL Open Font License 1.1.'
                      : 'Font files (AmiriQuran-Regular, Amiri-Regular, and Amiri-Bold) are bundled offline under the SIL Open Font License 1.1.',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.security_outlined,
                      size: 20,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Commercial Rights Clearance',
                        style: AppTypography.titleMedium(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'تم تدقيق كافة محتويات التطبيق وحزم البيانات والخطوط والمكتبات للتأكد من خلوها من أي قيود تمنع التوزيع التجاري، واستبعاد أي نصوص مشروطة بالمشاركة بالمثل (CC BY-SA).'
                      : 'All bundled datasets, typefaces, and dependencies have been verified for unencumbered commercial distribution. Copyleft (CC BY-SA) transliteration assets are excluded.',
                  style: AppTypography.bodySmall(context),
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.verified_user_outlined,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                  title: Text(
                    isArabic ? 'سجل الأمانة العلمية والتراخيص الكاملة' : 'View Full Content Provenance & Rights',
                    style: AppTypography.bodyMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                  ),
                  subtitle: Text(
                    isArabic
                        ? 'توثيق رسمي لمصادر القرآن والتراجم والخطوط والخوارزميات وسياسة الصوتيات'
                        : 'Official registers for Quran, translations, fonts, algorithms, and audio policies',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/provenance'),
                ),
              ],
            ),
          ),
        ],
      ),

      // Section: About & Sadaqah Jariyah Pledge
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(isArabic ? 'عن نور' : 'About NOOR (نور)', context),
          AppCard(
            backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.volunteer_activism_outlined,
                      size: 22,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      isArabic ? 'صدقة جارية' : 'Sadaqah Jariyah (صدقة جارية)',
                      style: AppTypography.titleMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  isArabic
                      ? 'تطبيق نور الرحمن إسلامي مجاني بالكامل، مصمم ليعمل بدون إنترنت بنسبة ١٠٠٪، خالٍ تماماً من الإعلانات والتتبع وجمع البيانات، وبدون أي محتوى ديني مُولّد آلياً. جميع النصوص مستمدة ومحققة من المصادر الإسلامية المعتمدة.'
                      : 'Noor Al-Rahman (NOOR) is completely free, 100% offline-first, built with zero ads, zero tracking, zero telemetries, and zero AI-generated religious content. All religious texts are strictly preserved from verified traditional sources.',
                  style: AppTypography.bodySmall(context).copyWith(
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  isArabic
                      ? 'الإصدار 1.0.0 • نسخة الإنتاج المعتمدة'
                      : 'Version 1.0.0 • Production Release',
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.gold : AppColors.goldMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView.builder(
        padding: AppSpacing.screenPadding,
        itemCount: sections.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == sections.length - 1 ? AppSpacing.xl : AppSpacing.lg,
            ),
            child: sections[index](context),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, BuildContext context) {
    return AppSectionHeader(
      title: title,
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: 4, right: 4),
    );
  }
}
