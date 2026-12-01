import 'package:flutter/material.dart';

import 'app/noor_root_app.dart';
import 'core/initialization/app_initializer.dart';
import 'core/routing/onboarding_preferences.dart';
import 'core/utils/perf_tracker.dart';

void main() async {
  PerfTracker.start('ColdLaunch');
  WidgetsFlutterBinding.ensureInitialized();
  PerfTracker.step('ColdLaunch', 'WidgetsBindingInitialized');

  await OnboardingPreferences.init();
  PerfTracker.step('ColdLaunch', 'OnboardingPreferencesInitialized');

  // Centralized startup: ensures recovery, seed content update, and migrations
  final initResult = await const AppInitializer().initialize();
  PerfTracker.step('ColdLaunch', 'AppInitializerDone');

  runApp(
    NoorRootApp(
      db: initResult.db,
      backupService: initResult.backupService,
      initialRecoveryResult: initResult.recoveryResult,
    ),
  );
  PerfTracker.step('ColdLaunch', 'runAppCalled');
}
