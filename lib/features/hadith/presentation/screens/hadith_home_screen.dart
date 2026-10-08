import 'package:flutter/material.dart';

import '../../../../core/routing/development_placeholder_screen.dart';
import '../../../../core/localization/generated/app_localizations.dart';

class HadithHomeScreen extends StatelessWidget {
  const HadithHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DevelopmentPlaceholderScreen(
      featureName: AppLocalizations.of(context).navHadith,
    );
  }
}
