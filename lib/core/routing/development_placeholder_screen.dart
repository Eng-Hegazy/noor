import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';

/// Shown for any feature not yet implemented. Exists specifically so no
/// screen ever ships with fabricated religious content standing in for
/// the real thing — per "if a feature is not implemented yet, show a
/// proper development-safe placeholder rather than fabricated religious
/// content."
///
/// [featureName] is passed in already localized by the caller (each
/// feature's own nav label, e.g. AppLocalizations.of(context).navQuran)
/// rather than looked up here, since this widget doesn't know which
/// feature it's standing in for.
class DevelopmentPlaceholderScreen extends StatelessWidget {
  const DevelopmentPlaceholderScreen({required this.featureName, super.key});

  final String featureName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(featureName)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.construction_outlined,
                size: 40,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.featureNotYetAvailable,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.featureNotYetAvailableBody,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
