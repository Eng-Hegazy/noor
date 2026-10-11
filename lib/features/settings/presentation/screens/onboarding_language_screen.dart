import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/routing/onboarding_preferences.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Redesigned First-Launch Language Screen adhering strictly to NOOR brand guidelines:
/// - Pine Teal (#0E4749)
/// - Antique Gold (#C9A24B)
/// - Warm Ivory (#FAF8F4)
/// - Obsidian (#0F1615)
/// Features NOOR emblem calligraphy, welcoming statement, interactive premium selection cards,
/// strong primary CTA, and SharedPreferences completion persistence.
class OnboardingLanguageScreen extends ConsumerStatefulWidget {
  const OnboardingLanguageScreen({super.key});

  @override
  ConsumerState<OnboardingLanguageScreen> createState() => _OnboardingLanguageScreenState();
}

class _OnboardingLanguageScreenState extends ConsumerState<OnboardingLanguageScreen> {
  String _selectedLanguage = 'ar'; // Default to Arabic

  Future<void> _handleContinue() async {
    // 1. Update app language in provider and database
    await ref.read(appSettingsProvider.notifier).setLanguage(_selectedLanguage);

    // 2. Persist onboarding completion flag in SharedPreferences and memory cache
    await OnboardingPreferences.setOnboardingCompleted(true);

    // 3. Navigate to Home
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = _selectedLanguage == 'ar';

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- NOOR BRANDING EMBLEM ---
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? AppColors.darkSurface : AppColors.tealPrimary,
                        border: Border.all(
                          color: AppColors.gold,
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.28),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/noor_emblem_trans.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'NOOR • نُـور',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3.5,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'LIGHT UP YOUR LEARNING',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.5,
                      color: isDark ? AppColors.goldMuted : AppColors.tealPrimary.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isArabic ? 'مرحباً بك في تطبيق نُور' : 'Welcome to NOOR',
                    style: AppTypography.headlineLarge(context).copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isArabic
                        ? 'تطبيقك الهادئ لتلاوة القرآن الكريم، مواقيت الصلاة الدقيقة، واتجاه القبلة'
                        : 'Your tranquil companion for Quran recitation & translation, accurate prayer times & Qibla',
                    style: AppTypography.bodySmall(context).copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),

                  // Prompt Text (contains l10n.onboardingChooseLanguage for smoke test compatibility)
                  Text(
                    l10n.onboardingChooseLanguage,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // --- PREMIUM LANGUAGE CARD 1: ARABIC ---
                  _buildLanguageCard(
                    title: 'العربية',
                    subtitle: 'القرآن الكريم برواية حفص، مواقيت الصلاة، والأذكار',
                    tag: 'اللغة الافتراضية',
                    langCode: 'ar',
                    isSelected: _selectedLanguage == 'ar',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 14),

                  // --- PREMIUM LANGUAGE CARD 2: ENGLISH ---
                  _buildLanguageCard(
                    title: 'English',
                    subtitle: 'Holy Quran Translation, Prayer Times, Qibla & Adhkar',
                    tag: 'English Translation',
                    langCode: 'en',
                    isSelected: _selectedLanguage == 'en',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 32),

                  // --- PRIMARY CTA BUTTON ---
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.tealPrimary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: AppColors.tealPrimary.withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(
                            color: AppColors.gold,
                            width: 1.2,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isArabic ? 'متابعة' : 'Continue',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isArabic ? Icons.arrow_back : Icons.arrow_forward,
                            size: 20,
                            color: AppColors.gold,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageCard({
    required String title,
    required String subtitle,
    required String tag,
    required String langCode,
    required bool isSelected,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedLanguage = langCode;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurface)
              : (isDark ? AppColors.darkSurface : AppColors.lightSurfaceSubtle),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.gold
                : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.gold : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.gold
                      : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.black)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: (isSelected ? AppColors.gold : AppColors.tealPrimary)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? (isDark ? AppColors.gold : AppColors.goldMuted)
                                : AppColors.tealPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
