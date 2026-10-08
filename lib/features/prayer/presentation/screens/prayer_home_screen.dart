import 'package:flutter/material.dart';

import '../../../../core/routing/development_placeholder_screen.dart';
import '../../../../core/localization/generated/app_localizations.dart';

class PrayerHomeScreen extends StatelessWidget {
  const PrayerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DevelopmentPlaceholderScreen(
      featureName: AppLocalizations.of(context).navPrayer,
    );
  }
}
