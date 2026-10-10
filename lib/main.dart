import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/routing/onboarding_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await OnboardingPreferences.init();
  runApp(const ProviderScope(child: NoorApp()));
}
