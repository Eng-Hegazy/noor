import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../accessibility/accessible_tap_target.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../utils/perf_tracker.dart';

/// The foundational 4-destination application navigation shell for NOOR.
///
/// Implements the approved primary navigation:
/// 1. Home (`/home`)
/// 2. Qur'an (`/quran`)
/// 3. Prayer & Qibla (`/prayer`)
/// 4. Remembrance (`/adhkar`)
///
/// Contains NO fifth "Tools" or "More" tab.
/// Settings is an accessible app-level action in the Top App Bar (`⚙`).
/// Accommodates a dedicated docking slot for the persistent floating audio mini-player.
class AppShell extends StatelessWidget {
  const AppShell({
    this.child,
    this.navigationShell,
    this.currentIndex,
    super.key,
  });

  final Widget? child;
  final StatefulNavigationShell? navigationShell;
  final int? currentIndex;

  static int calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/quran')) return 1;
    if (location.startsWith('/worship') ||
        location.startsWith('/prayer') ||
        location.startsWith('/qibla') ||
        location.startsWith('/adhkar') ||
        location.startsWith('/tasbeeh') ||
        location.startsWith('/qada') ||
        location.startsWith('/mosque') ||
        location.startsWith('/travel')) {
      return 2;
    }
    if (location.startsWith('/library') ||
        location.startsWith('/hadith') ||
        location.startsWith('/calendar') ||
        location.startsWith('/ramadan') ||
        location.startsWith('/good-deeds') ||
        location.startsWith('/names-of-allah') ||
        location.startsWith('/prayer-guide') ||
        location.startsWith('/hajj-umrah') ||
        location.startsWith('/alphabet') ||
        location.startsWith('/sharing') ||
        location.startsWith('/settings') ||
        location.startsWith('/provenance') ||
        location.startsWith('/reciters')) {
      return 3;
    }
    return 0; // Default to Home (اليوم)
  }

  void _onItemTapped(int index, BuildContext context) {
    final from = navigationShell?.currentIndex ?? currentIndex ?? 0;
    PerfTracker.start('TabSwitch_${from}_to_$index');
    if (navigationShell != null) {
      navigationShell!.goBranch(
        index,
        initialLocation: index == navigationShell!.currentIndex,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        PerfTracker.finish('TabSwitch_${from}_to_$index', 'TabRendered');
      });
      return;
    }
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/quran');
        break;
      case 2:
        context.go('/worship');
        break;
      case 3:
        context.go('/library');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final int selectedIndex = navigationShell != null
        ? navigationShell!.currentIndex
        : (currentIndex ?? calculateSelectedIndex(context));
    final Widget bodyWidget = navigationShell ?? child ?? const SizedBox.shrink();

    return Scaffold(
      body: bodyWidget,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
              width: 1.0,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (idx) => _onItemTapped(idx, context),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l10n.navToday,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book_rounded),
              label: l10n.navQuran,
            ),
            NavigationDestination(
              icon: const Icon(Icons.spa_outlined),
              selectedIcon: const Icon(Icons.spa_rounded),
              label: l10n.navWorship,
            ),
            NavigationDestination(
              icon: const Icon(Icons.local_library_outlined),
              selectedIcon: const Icon(Icons.local_library_rounded),
              label: l10n.navLibrary,
            ),
          ],
        ),
      ),
    );
  }
}

/// A standard, calm Top App Bar with a consistent Settings gear icon (`⚙`)
/// accessible from major application contexts without navigating all the way back to Home.
class NoorAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NoorAppBar({
    required this.title,
    this.showSettings = true,
    this.actions,
    this.leading,
    super.key,
  });

  final Widget title;
  final bool showSettings;
  final List<Widget>? actions;
  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppBar(
      title: title,
      leading: leading,
      actions: [
        if (actions != null) ...actions!,
        if (showSettings)
          AccessibleTapTarget(
            semanticLabel: l10n.settingsTitle,
            onTap: () {
              PerfTracker.start('OpenSettings');
              context.push('/settings');
            },
            child: const Icon(Icons.settings_outlined),
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}
