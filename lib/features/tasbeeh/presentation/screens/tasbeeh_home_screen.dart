import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Digital Tasbeeh counter screen with local persistence.
///
/// Features:
/// 1. Tactile, generous tap area for unhurried dhikr
/// 2. Traditional presets (SubhanAllah 33, Alhamdulillah 33, Allahu Akbar 34, etc.)
/// 3. Subtle haptic feedback per tap
/// 4. Zero streaks, zero gamification, zero psychological pressure
/// 5. Persistent count stored in local SQLite via [SettingsRepository]
class TasbeehHomeScreen extends ConsumerStatefulWidget {
  const TasbeehHomeScreen({super.key});

  @override
  ConsumerState<TasbeehHomeScreen> createState() => _TasbeehHomeScreenState();
}

class _TasbeehHomeScreenState extends ConsumerState<TasbeehHomeScreen> {
  static const List<(String, String, int, String)> _presets = [
    ('سُبْحَانَ اللَّهِ', 'SubhanAllah', 33, 'tasbeeh_subhanallah'),
    ('الْحَمْدُ لِلَّهِ', 'Alhamdulillah', 33, 'tasbeeh_alhamdulillah'),
    ('اللَّهُ أَكْبَرُ', 'Allahu Akbar', 34, 'tasbeeh_allahuakbar'),
    ('أَسْتَغْفِرُ اللَّهَ', 'Astaghfirullah', 100, 'tasbeeh_astaghfirullah'),
    ('لَا إِلَٰهَ إِلَّا اللَّهُ', 'La ilaha illa Allah', 100, 'tasbeeh_lailahaillallah'),
  ];

  int _selectedPresetIndex = 0;
  int _count = 0;
  Timer? _persistTimer;
  int? _pendingPersistCount;
  String? _pendingPersistKey;
  int? _pendingPersistTarget;

  @override
  void initState() {
    super.initState();
    _loadCount();
  }

  @override
  void dispose() {
    _flushPendingPersist();
    super.dispose();
  }

  void _flushPendingPersist() {
    _persistTimer?.cancel();
    _persistTimer = null;
    if (_pendingPersistKey != null && _pendingPersistCount != null) {
      try {
        final repo = ref.read(settingsRepositoryProvider);
        repo.setTasbeehCount(
          _pendingPersistKey!,
          _pendingPersistCount!,
          targetCount: _pendingPersistTarget ?? 0,
        );
      } catch (_) {}
      _pendingPersistKey = null;
      _pendingPersistCount = null;
      _pendingPersistTarget = null;
    }
  }

  void _schedulePersist(int newCount) {
    _pendingPersistKey = _currentKey;
    _pendingPersistCount = newCount;
    _pendingPersistTarget = _currentTarget;
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 350), () {
      _flushPendingPersist();
    });
  }

  String get _currentKey => _presets[_selectedPresetIndex].$4;
  int get _currentTarget => _presets[_selectedPresetIndex].$3;

  Future<void> _loadCount() async {
    try {
      final repo = ref.read(settingsRepositoryProvider);
      final count = await repo.getTasbeehCount(_currentKey);
      if (mounted) {
        setState(() {
          _count = count;
        });
      }
    } catch (_) {
      // Default to 0 if db not ready or in mock test environment
    }
  }

  void _onPresetChanged(int index) {
    if (index == _selectedPresetIndex) return;
    _flushPendingPersist();
    setState(() {
      _selectedPresetIndex = index;
      _count = 0;
    });
    _loadCount();
  }

  void _increment() {
    final newCount = _count + 1;
    if (_currentTarget > 0 && newCount % _currentTarget == 0) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    setState(() {
      _count = newCount;
    });
    _schedulePersist(newCount);
  }

  void _confirmReset(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text(isArabic ? 'إعادة ضبط العداد؟' : 'Reset Counter?'),
          content: Text(
            isArabic
                ? 'هل أنت متأكد من تصفير عداد التسبيح؟'
                : 'Are you sure you want to reset the tasbeeh counter to zero?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            TextButton(
              onPressed: () {
                _persistTimer?.cancel();
                _pendingPersistKey = null;
                _pendingPersistCount = null;
                setState(() => _count = 0);
                final repo = ref.read(settingsRepositoryProvider);
                repo.resetTasbeehCount(_currentKey);
                Navigator.pop(dialogContext);
              },
              child: Text(isArabic ? 'تصفير' : 'Reset', style: const TextStyle(color: AppColors.error)),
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
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final currentPreset = _presets[_selectedPresetIndex];
    final target = currentPreset.$3;
    final progress = (target > 0) ? (_count % target) / target : 0.0;

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navTasbeeh),
        showSettings: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double availableHeight =
                constraints.maxHeight.isFinite ? constraints.maxHeight : 600.0;
            final bool isCompact = availableHeight < 560;
            final double circleSize = isCompact
                ? (availableHeight * 0.36).clamp(160.0, 240.0)
                : 240.0;
            final double innerCircleSize = (circleSize - 30.0).clamp(130.0, 210.0);
            final double counterFontSize = isCompact
                ? (circleSize * 0.25).clamp(36.0, 56.0)
                : 56.0;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight.isFinite ? constraints.maxHeight : 0.0,
                ),
                child: IntrinsicHeight(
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
                                  label: Text(isArabic ? preset.$1 : preset.$2),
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
                                      _onPresetChanged(index);
                                    }
                                  },
                                ),
                              );
                            }),
                          ),
                        ),

                        SizedBox(height: isCompact ? AppSpacing.md : AppSpacing.lg),

                        // Active Dhikr Arabic & English
                        Text(
                          currentPreset.$1,
                          style: AppTypography.quranVerse(
                            context,
                            fontSize: isCompact ? 22 : 28,
                          ),
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '${isArabic ? currentPreset.$1 : currentPreset.$2} • ${isArabic ? 'الهدف: $target' : 'Target: $target'}',
                          style: AppTypography.caption(context).copyWith(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        // Central Counter Touch Area
                        // Allows generous, unhurried, distraction-free tapping across the
                        // spacious central zone, honoring the "Tap anywhere" instruction.
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _increment,
                            child: Semantics(
                              button: true,
                              label: isArabic ? 'عد الذكر' : 'Count dhikr',
                              hint: isArabic ? 'اضغط لزيادة العداد' : 'Tap to increment tasbeeh count',
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Material(
                                    color: Colors.transparent,
                                    shape: const CircleBorder(),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkResponse(
                                      onTap: _increment,
                                      containedInkWell: true,
                                      highlightShape: BoxShape.circle,
                                      splashColor: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                                      highlightColor: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Circular Progress Track
                                          SizedBox(
                                            width: circleSize,
                                            height: circleSize,
                                            child: CircularProgressIndicator(
                                              value: progress == 0.0 && _count > 0 ? 1.0 : progress,
                                              strokeWidth: isCompact ? 6 : 8,
                                              backgroundColor: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                isDark ? AppColors.gold : AppColors.tealPrimary,
                                              ),
                                            ),
                                          ),

                                          // Inner Counter Circle
                                          Container(
                                            width: innerCircleSize,
                                            height: innerCircleSize,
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
                                            child: Padding(
                                              padding: const EdgeInsets.all(AppSpacing.sm),
                                              child: Center(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Column(
                                                    mainAxisSize: MainAxisSize.min,
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        '$_count',
                                                        style: TextStyle(
                                                          fontSize: counterFontSize,
                                                          fontWeight: FontWeight.bold,
                                                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                                        ),
                                                      ),
                                                      Text(
                                                        isArabic ? 'اضغط في أي مكان' : 'Tap anywhere',
                                                        style: AppTypography.caption(context),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Action Bar (Reset)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AccessibleTapTarget(
                              semanticLabel: isArabic ? 'إعادة ضبط العداد' : 'Reset counter',
                              onTap: () => _confirmReset(context),
                              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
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
                                    Text(isArabic ? 'تصفير' : 'Reset', style: AppTypography.titleMedium(context)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: isCompact ? AppSpacing.sm : AppSpacing.lg),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
