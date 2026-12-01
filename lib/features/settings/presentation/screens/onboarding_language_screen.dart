import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/routing/onboarding_preferences.dart';
import '../../../../core/theme/app_colors.dart';

/// Redesigned First-Launch Language Screen adhering strictly to NOOR brand guidelines:
/// - Midnight Navy (#0B1A30 / #0F2646)
/// - Antique Gold (#C9A24B)
/// - Warm Ivory / Pure Clean Light (#FAF8F4 / #FFFFFF)
/// Features transparent NOOR emblem, welcoming statement, interactive selection cards,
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
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFF8F9FA),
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
                  // --- NOOR BRANDING EMBLEM (TRANSPARENT, NO SQUARE BACKGROUND) ---
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: isDark
                              ? const [Color(0xFF14243C), Color(0xFF0C1626)]
                              : const [Color(0xFF0E2A47), Color(0xFF163E66)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: AppColors.gold,
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.28),
                            blurRadius: 22,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(14),
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/noor_emblem.png',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/images/noor_emblem_trans.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // --- SINGLE CLEAR BRAND TITLE ---
                  Text(
                    isArabic ? 'نُـور الـرَّحْـمَـن' : 'NOOR AL-RAHMAN',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: isArabic ? 0.5 : 2.5,
                      color: isDark ? AppColors.gold : AppColors.navyPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // --- CLEAN WELCOMING SUBTITLE ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      isArabic
                          ? 'رفيقك الهادئ لتلاوة القرآن الكريم، مواقيت الصلاة، والذكر'
                          : 'Your tranquil companion for the Holy Quran, prayer times & adhkar',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // --- PROMPT PILL (CLEAN & COMPACT) ---
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.gold : AppColors.navyPrimary).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (isDark ? AppColors.gold : AppColors.navyPrimary).withValues(alpha: 0.18),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        isArabic ? 'اختر لغة التطبيق للمتابعة' : l10n.onboardingChooseLanguage,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.gold : AppColors.navyPrimary,
                          letterSpacing: 0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // --- PREMIUM LANGUAGE CARD 1: ARABIC ---
                  _buildLanguageCard(
                    title: 'العربية',
                    subtitle: 'القرآن الكريم برواية حفص، مواقيت الصلاة، والأذكار',
                    tag: isArabic ? 'اللغة الافتراضية' : 'Default',
                    langCode: 'ar',
                    isSelected: _selectedLanguage == 'ar',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),

                  // --- PREMIUM LANGUAGE CARD 2: ENGLISH ---
                  _buildLanguageCard(
                    title: 'English',
                    subtitle: 'Holy Quran Translation, Prayer Times, Qibla & Adhkar',
                    tag: isArabic ? 'ترجمة معتمدة' : 'Translation',
                    langCode: 'en',
                    isSelected: _selectedLanguage == 'en',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 28),

                  // --- PRIMARY CTA BUTTON ---
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent(context),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: AppColors.accent(context).withValues(alpha: 0.35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isArabic ? 'متابعة' : 'Continue',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isArabic ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                            size: 18,
                            color: Colors.white,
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.darkSurfaceSubtle : Colors.white)
              : (isDark ? AppColors.darkSurface : const Color(0xFFF1F3F5)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.gold
                : (isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0)),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.22),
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
                      : (isDark ? AppColors.darkTextTertiary : const Color(0xFF94A3B8)),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded, size: 16, color: Colors.black)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: (isSelected ? AppColors.gold : AppColors.tealPrimary)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? (isDark ? AppColors.gold : const Color(0xFF946200))
                                  : (isDark ? AppColors.goldMuted : AppColors.tealPrimary),
                            ),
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
                      height: 1.35,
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
