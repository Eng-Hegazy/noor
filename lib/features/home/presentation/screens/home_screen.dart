import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';

/// The real Home screen (per the spec: personalized summary of prayer
/// times, khatmah progress, etc.) is intentionally left for a later
/// milestone since it surfaces data from every other feature and
/// shouldn't be built before those features exist. This is a minimal
/// navigation hub for the scaffolding milestone only.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _NavCard(label: l10n.navQuran, onTap: () => context.go('/quran')),
          _NavCard(label: l10n.navPrayer, onTap: () => context.go('/prayer')),
          _NavCard(label: l10n.navAdhkar, onTap: () => context.go('/adhkar')),
          _NavCard(label: l10n.navMore, onTap: () => context.go('/more')),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
