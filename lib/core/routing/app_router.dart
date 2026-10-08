import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/quran/presentation/screens/quran_home_screen.dart';
import '../../features/quran/presentation/screens/quran_reader_screen.dart';
import '../../features/prayer/presentation/screens/prayer_home_screen.dart';
import '../../features/adhkar/presentation/screens/adhkar_home_screen.dart';
import '../../features/qibla/presentation/screens/qibla_home_screen.dart';
import '../../features/hadith/presentation/screens/hadith_home_screen.dart';
import '../../features/tasbeeh/presentation/screens/tasbeeh_home_screen.dart';
import '../../features/calendar/presentation/screens/calendar_home_screen.dart';
import '../../features/good_deeds/presentation/screens/good_deeds_home_screen.dart';
import '../../features/sharing/presentation/screens/sharing_home_screen.dart';
import '../../features/settings/presentation/screens/settings_home_screen.dart';
import '../../features/settings/presentation/screens/onboarding_language_screen.dart';
import '../localization/generated/app_localizations.dart';
import '../navigation/app_shell.dart';
import 'app_error_screen.dart';

/// Top-level route table for the scaffolding milestone. 'More' fans out
/// to Qibla/Hadith/Tasbeeh/Calendar/GoodDeeds/Sharing/Settings — those
/// don't get their own bottom-tab slots per the approved nav shell
/// (Splash → Onboarding → Home → Qur'an → Prayer → Adhkar → More).
final GoRouter appRouter = GoRouter(
  initialLocation: '/onboarding',
  errorBuilder: (context, state) => AppErrorScreen(error: state.error),
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingLanguageScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) {
        return AppShell(
          currentIndex: AppShell.calculateSelectedIndex(context),
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/quran',
          builder: (context, state) => const QuranHomeScreen(),
          routes: [
            GoRoute(
              path: 'reader',
              builder: (context, state) {
                final surahStr = state.uri.queryParameters['surah'] ?? '1';
                final ayahStr = state.uri.queryParameters['ayah'] ?? '1';
                final surahNumber = int.tryParse(surahStr) ?? 1;
                final ayahNumber = int.tryParse(ayahStr) ?? 1;
                return QuranReaderScreen(
                  initialSurahNumber: surahNumber,
                  initialAyahNumber: ayahNumber,
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/prayer',
          builder: (context, state) => const PrayerHomeScreen(),
        ),
        GoRoute(
          path: '/adhkar',
          builder: (context, state) => const AdhkarHomeScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/more',
      builder: (context, state) => const _MoreMenuScreen(),
    ),
    GoRoute(
      path: '/qibla',
      builder: (context, state) => const QiblaHomeScreen(),
    ),
    GoRoute(
      path: '/hadith',
      builder: (context, state) => const HadithHomeScreen(),
    ),
    GoRoute(
      path: '/tasbeeh',
      builder: (context, state) => const TasbeehHomeScreen(),
    ),
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarHomeScreen(),
    ),
    GoRoute(
      path: '/good-deeds',
      builder: (context, state) => const GoodDeedsHomeScreen(),
    ),
    GoRoute(
      path: '/sharing',
      builder: (context, state) => const SharingHomeScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsHomeScreen(),
    ),
  ],
);

class _MoreMenuScreen extends StatelessWidget {
  const _MoreMenuScreen();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final items = <(String, String)>[
      (l10n.navQibla, '/qibla'),
      (l10n.navHadith, '/hadith'),
      (l10n.navTasbeeh, '/tasbeeh'),
      (l10n.navCalendar, '/calendar'),
      (l10n.navGoodDeeds, '/good-deeds'),
      (l10n.navSharing, '/sharing'),
      (l10n.settingsTitle, '/settings'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreTitle)),
      body: ListView(
        children: [
          for (final (label, path) in items)
            ListTile(
              title: Text(label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => GoRouter.of(context).go(path),
            ),
        ],
      ),
    );
  }
}
