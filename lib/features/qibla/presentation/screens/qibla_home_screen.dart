import 'package:flutter/material.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/qibla_compass.dart';

/// Standalone Qibla screen (accessible via deep-link or direct route).
class QiblaHomeScreen extends StatelessWidget {
  const QiblaHomeScreen({
    this.latitude = 21.4225,
    this.longitude = 39.8262,
    super.key,
  });

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(l10n.navQibla),
        showSettings: true,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: QiblaCompass(
          latitude: latitude,
          longitude: longitude,
        ),
      ),
    );
  }
}
