import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_state_widget.dart';
import '../../../../data/models/mosque_profile.dart';
import '../../../../data/repositories/mosque_profile_repository.dart';

/// Screen allowing users to manage local mosque profiles, Iqama offset minutes,
/// and pre-Iqama departure reminders.
class MosqueProfileScreen extends ConsumerStatefulWidget {
  const MosqueProfileScreen({super.key});

  @override
  ConsumerState<MosqueProfileScreen> createState() => _MosqueProfileScreenState();
}

class _MosqueProfileScreenState extends ConsumerState<MosqueProfileScreen> {
  void _showAddMosqueDialog(BuildContext context, bool isArabic) {
    final nameCtrl = TextEditingController();
    final fajrCtrl = TextEditingController(text: '25');
    final dhuhrCtrl = TextEditingController(text: '15');
    final asrCtrl = TextEditingController(text: '15');
    final maghribCtrl = TextEditingController(text: '10');
    final ishaCtrl = TextEditingController(text: '15');
    final reminderCtrl = TextEditingController(text: '10');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'إضافة مسجد جديد' : 'Add New Mosque Profile',
                  style: AppTypography.cardTitle(context).copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'اسم المسجد' : 'Mosque Name',
                    hintText: isArabic ? 'مثال: مسجد النور' : 'e.g. Al-Noor Mosque',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic ? 'دقائق الإقامة بعد الأذان لكل صلاة' : 'Iqama offset (minutes after Adhan)',
                  style: AppTypography.titleMedium(context).copyWith(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: fajrCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'الفجر' : 'Fajr',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: dhuhrCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'الظهر' : 'Dhuhr',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: asrCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'العصر' : 'Asr',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: maghribCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'المغرب' : 'Maghrib',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: ishaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'العشاء' : 'Isha',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: reminderCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'تنبيه الخروج' : 'Leave reminder',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) return;

                      final profile = MosqueProfile(
                        id: 'mosque_${DateTime.now().millisecondsSinceEpoch}',
                        name: name,
                        fajrIqama: '+${fajrCtrl.text.trim()}m',
                        dhuhrIqama: '+${dhuhrCtrl.text.trim()}m',
                        asrIqama: '+${asrCtrl.text.trim()}m',
                        maghribIqama: '+${maghribCtrl.text.trim()}m',
                        ishaIqama: '+${ishaCtrl.text.trim()}m',
                        reminderMinutes: int.tryParse(reminderCtrl.text.trim()) ?? 10,
                        isDefault: true,
                        updatedAt: DateTime.now(),
                      );

                      await ref.read(mosqueProfilesProvider.notifier).save(profile);
                      if (sheetCtx.mounted) {
                        Navigator.pop(sheetCtx);
                      }
                    },
                    child: Text(isArabic ? 'حفظ المسجد' : 'Save Mosque'),
                  ),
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
    final profiles = ref.watch(mosqueProfilesProvider);

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(isArabic ? 'إقامة المسجد المحلي' : 'Local Mosque & Iqama'),
        showSettings: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMosqueDialog(context, isArabic),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(isArabic ? 'إضافة مسجد' : 'Add Mosque'),
      ),
      body: profiles.isEmpty
          ? AppStateWidget.empty(
              icon: Icons.mosque_outlined,
              title: isArabic ? 'لا توجد مساجد مسجلة بعد' : 'No mosques configured yet',
              message: isArabic
                  ? 'أضف المسجد الذي تصلي فيه وسجل أوقات إقامته وتنبيهات الخروج لصلاة الجماعة.'
                  : 'Add your local mosque to track custom Iqama times and receive departure alerts for congregational prayer.',
              actionLabel: isArabic ? 'إضافة مسجد' : 'Add Mosque',
              onAction: () => _showAddMosqueDialog(context, isArabic),
            )
          : ListView.builder(
              padding: AppSpacing.screenPadding,
              itemCount: profiles.length,
              itemBuilder: (context, index) {
                final p = profiles[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: AppCard(
                    borderColor: p.isDefault ? (isDark ? AppColors.gold : AppColors.tealPrimary) : null,
                    backgroundColor: p.isDefault
                        ? (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08)
                        : null,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.mosque,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                p.name,
                                style: AppTypography.titleMedium(context).copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (p.isDefault)
                              Chip(
                                label: Text(
                                  isArabic ? 'المسجد الفعال' : 'Active',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () async {
                                await ref.read(mosqueProfilesProvider.notifier).delete(p.id);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isArabic
                              ? 'فترات الإقامة بعد الأذان: فجر ${p.fajrIqama} • ظهر ${p.dhuhrIqama} • عصر ${p.asrIqama} • مغرب ${p.maghribIqama} • عشاء ${p.ishaIqama}'
                              : 'Iqama offsets: Fajr ${p.fajrIqama} • Dhuhr ${p.dhuhrIqama} • Asr ${p.asrIqama} • Maghrib ${p.maghribIqama} • Isha ${p.ishaIqama}',
                          style: AppTypography.caption(context).copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isArabic
                              ? 'تنبيه الخروج من البيت: قبل الإقامة بـ ${p.reminderMinutes} دقيقة'
                              : 'Departure reminder: ${p.reminderMinutes} min before Iqama',
                          style: AppTypography.caption(context).copyWith(
                            fontSize: 11,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                        if (!p.isDefault) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton.icon(
                              onPressed: () async {
                                await ref.read(mosqueProfilesProvider.notifier).setDefault(p.id);
                              },
                              icon: const Icon(Icons.check, size: 16),
                              label: Text(isArabic ? 'تعيين كمسجد رئيسي' : 'Set as Active Mosque'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
