import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Digital Tasbeeh counter screen.
///
/// Features:
/// 1. Tactile, generous tap area for unhurried dhikr
/// 2. Traditional presets (SubhanAllah 33, Alhamdulillah 33, Allahu Akbar 34, etc.)
/// 3. Subtle haptic feedback per tap
/// 4. Zero streaks, zero gamification, zero psychological pressure
class TasbeehHomeScreen extends StatefulWidget {
  const TasbeehHomeScreen({super.key});

  @override
  State<TasbeehHomeScreen> createState() => _TasbeehHomeScreenState();
}

class _TasbeehHomeScreenState extends State<TasbeehHomeScreen> {
  static const List<(String, String, int)> _presets = [
    ('سُبْحَانَ اللَّهِ', 'SubhanAllah', 33),
    ('الْحَمْدُ لِلَّهِ', 'Alhamdulillah', 33),
    ('اللَّهُ أَكْبَرُ', 'Allahu Akbar', 34),
    ('أَسْتَغْفِرُ اللَّهَ', 'Astaghfirullah', 100),
    ('لَا إِلَٰهَ إِلَّا اللَّهُ', 'La ilaha illa Allah', 100),
  ];

  int _selectedPresetIndex = 0;
  int _count = 0;

  void _increment() {
    HapticFeedback.lightImpact();
    setState(() {
      _count++;
    });
  }

  void _confirmReset(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: const Text('Reset Counter?'),
          content: const Text('Are you sure you want to reset the tasbeeh counter to zero?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() => _count = 0);
                Navigator.pop(dialogContext);
              },
              child: const Text('Reset', style: TextStyle(color: AppColors.error)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentPreset = _presets[_selectedPresetIndex];
    final target = currentPreset.$3;
    final progress = (target > 0) ? (_count % target) / target : 0.0;

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navTasbeeh),
        showSettings: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            children: [
              // Presets Choice Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_presets.length, (index) {
                    final preset = _presets[index];
                    final isSelected = _selectedPresetIndex == index;

                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        label: Text(preset.$2),
                        selected: isSelected,
                        selectedColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              _selectedPresetIndex = index;
                              _count = 0;
                            });
                          }
                        },
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Active Dhikr Arabic & English
              Text(
                currentPreset.$1,
                style: AppTypography.quranVerse(context, fontSize: 28),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${currentPreset.$2} • Target: $target',
                style: AppTypography.caption(context).copyWith(
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const Spacer(),

              // Circular Counter Tap Target
              Center(
                child: AccessibleTapTarget(
                  semanticLabel: 'Count dhikr',
                  semanticHint: 'Double tap to increment tasbeeh count',
                  onTap: _increment,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Circular Progress Track
                      SizedBox(
                        width: 240,
                        height: 240,
                        child: CircularProgressIndicator(
                          value: progress == 0.0 && _count > 0 ? 1.0 : progress,
                          strokeWidth: 8,
                          backgroundColor: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ),
                      ),

                      // Inner Counter Circle
                      Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          border: Border.all(
                            color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$_count',
                              style: TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                            Text(
                              'Tap anywhere',
                              style: AppTypography.caption(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Action Bar (Reset)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AccessibleTapTarget(
                    semanticLabel: 'Reset counter',
                    onTap: () => _confirmReset(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                        border: Border.all(
                          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.refresh, size: 18),
                          const SizedBox(width: AppSpacing.sm),
                          Text('Reset', style: AppTypography.titleMedium(context)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
