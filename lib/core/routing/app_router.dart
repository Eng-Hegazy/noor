import 'package:go_router/go_router.dart';

import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/quran/presentation/screens/quran_home_screen.dart';
import '../../features/quran/presentation/screens/quran_reader_screen.dart';
import '../../features/prayer/presentation/screens/prayer_home_screen.dart';
import '../../features/prayer/presentation/screens/monthly_prayer_timetable_screen.dart';
import '../../features/prayer/presentation/screens/qada_tracker_screen.dart';
import '../../features/prayer/presentation/screens/mosque_profile_screen.dart';
import '../../features/prayer/presentation/screens/travel_hub_screen.dart';
import '../../features/adhkar/presentation/screens/adhkar_home_screen.dart';
import '../../features/qibla/presentation/screens/qibla_home_screen.dart';
import '../../features/hadith/presentation/screens/hadith_home_screen.dart';
import '../../features/tasbeeh/presentation/screens/tasbeeh_home_screen.dart';
import '../../features/calendar/presentation/screens/calendar_home_screen.dart';
import '../../features/calendar/presentation/screens/ramadan_hub_screen.dart';
import '../../features/good_deeds/presentation/screens/good_deeds_home_screen.dart';
import '../../features/sharing/presentation/screens/sharing_home_screen.dart';
import '../../features/settings/presentation/screens/settings_home_screen.dart';
import '../../features/settings/presentation/screens/onboarding_language_screen.dart';
import '../../features/reference/presentation/screens/names_of_allah_screen.dart';
import '../../features/reference/presentation/screens/prayer_guide_screen.dart';
import '../../features/reference/presentation/screens/hajj_umrah_guide_screen.dart';
import '../../features/reference/presentation/screens/alphabet_guide_screen.dart';
import '../../features/settings/presentation/screens/content_provenance_screen.dart';
import '../../features/quran/presentation/screens/reciters_downloads_screen.dart';
import '../../features/ruqyah/presentation/screens/ruqyah_home_screen.dart';
import '../../features/worship/presentation/screens/worship_home_screen.dart';
import '../../features/library/presentation/screens/library_home_screen.dart';
import '../navigation/app_shell.dart';
import 'app_error_screen.dart';
import 'onboarding_preferences.dart';

/// Top-level route table for the scaffolding milestone. 'More' fans out
/// to Qibla/Hadith/Tasbeeh/Calendar/GoodDeeds/Sharing/Settings — those
/// don't get their own bottom-tab slots per the approved nav shell
/// (Splash → Onboarding → Home → Qur'an → Prayer → Adhkar → More).
GoRouter createAppRouter({String initialLocation = '/onboarding'}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => AppErrorScreen(error: state.error),
    redirect: (context, state) {
      if (OnboardingPreferences.isCompleted && state.matchedLocation == '/onboarding') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingLanguageScreen(),
      ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(
          navigationShell: navigationShell,
        );
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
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
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/worship',
              builder: (context, state) => const WorshipHomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/library',
              builder: (context, state) => const LibraryHomeScreen(),
            ),
          ],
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
      builder: (context, state) {
        final payload = state.extra as ShareCardPayload?;
        return SharingHomeScreen(initialPayload: payload);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsHomeScreen(),
    ),
    GoRoute(
      path: '/prayer-timetable',
      builder: (context, state) => const MonthlyPrayerTimetableScreen(),
    ),
    GoRoute(
      path: '/qada',
      builder: (context, state) => const QadaTrackerScreen(),
    ),
    GoRoute(
      path: '/mosque',
      builder: (context, state) => const MosqueProfileScreen(),
    ),
    GoRoute(
      path: '/travel',
      builder: (context, state) => const TravelHubScreen(),
    ),
    GoRoute(
      path: '/ramadan',
      builder: (context, state) => const RamadanHubScreen(),
    ),
    GoRoute(
      path: '/names-of-allah',
      builder: (context, state) => const NamesOfAllahScreen(),
    ),
    GoRoute(
      path: '/prayer-guide',
      builder: (context, state) => const PrayerGuideScreen(),
    ),
    GoRoute(
      path: '/hajj-umrah',
      builder: (context, state) => const HajjUmrahGuideScreen(),
    ),
    GoRoute(
      path: '/alphabet',
      builder: (context, state) => const AlphabetGuideScreen(),
    ),
    GoRoute(
      path: '/provenance',
      builder: (context, state) => const ContentProvenanceScreen(),
    ),
    GoRoute(
      path: '/reciters',
      builder: (context, state) => const RecitersDownloadsScreen(),
    ),
    GoRoute(
      path: '/ruqyah',
      builder: (context, state) => const RuqyahHomeScreen(),
    ),
  ],
  );
}

final GoRouter appRouter = createAppRouter();
