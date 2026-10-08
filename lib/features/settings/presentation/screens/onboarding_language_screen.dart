import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/providers/settings_provider.dart';

/// First-launch language selection. Only Arabic and English are wired
/// up for V1 (per the approved Tier A language decision); the other
/// requested languages appear once their translation sources are
/// individually verified, per the audit — this screen's list is not
/// meant to be extended just to look complete.
class OnboardingLanguageScreen extends ConsumerWidget {
  const OnboardingLanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.onboardingChooseLanguage,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 32),
              // Intentionally NOT run through AppLocalizations: a
              // language picker always shows each language's own name
              // in that language (its endonym), regardless of the
              // app's current locale — "English" and "العربية" are the
              // constant labels of the languages themselves, not
              // translatable UI copy.
              FilledButton(
                onPressed: () {
                  ref.read(appSettingsProvider.notifier).setLanguage('en');
                  context.go('/home');
                },
                child: const Text('English'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  ref.read(appSettingsProvider.notifier).setLanguage('ar');
                  context.go('/home');
                },
                child: const Text('العربية'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
