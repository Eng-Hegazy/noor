import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../accessibility/accessible_tap_target.dart';
import '../localization/generated/app_localizations.dart';
import '../theme/app_colors.dart';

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
    required this.child,
    required this.currentIndex,
    super.key,
  });

  final Widget child;
  final int currentIndex;

  static int calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/quran')) return 1;
    if (location.startsWith('/prayer') || location.startsWith('/qibla')) return 2;
    if (location.startsWith('/adhkar') ||
        location.startsWith('/hadith') ||
        location.startsWith('/tasbeeh') ||
        location.startsWith('/calendar')) {
      return 3;
    }
    return 0; // Default to Home
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/quran');
        break;
      case 2:
        context.go('/prayer');
        break;
      case 3:
        context.go('/adhkar');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
              width: 1.0,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (idx) => _onItemTapped(idx, context),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book),
              label: l10n.navQuran,
            ),
            NavigationDestination(
              icon: const Icon(Icons.access_time_outlined),
              selectedIcon: const Icon(Icons.access_time_filled),
              label: l10n.navPrayerAndQibla,
            ),
            NavigationDestination(
              icon: const Icon(Icons.spa_outlined),
              selectedIcon: const Icon(Icons.spa),
              label: l10n.navRemembrance,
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
            onTap: () => context.push('/settings'),
            child: const Icon(Icons.settings_outlined),
          ),
        const SizedBox(width: 8),
      ],
    );
  }
}
