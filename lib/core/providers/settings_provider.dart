import 'notification_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/drift/noor_database.dart';
import '../../data/repositories/settings_repository.dart';
import 'database_providers.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return SettingsRepository(db);
});

class AppSettingsState {
  const AppSettingsState({
    required this.languageCode,
    required this.themeMode,
    required this.calculationMethod,
    required this.madhhab,
    required this.manualAdjustmentMinutes,
  });

  final String languageCode;
  final String themeMode;
  final String calculationMethod;
  final String madhhab;
  final double manualAdjustmentMinutes;

  Locale get locale => Locale(languageCode);

  ThemeMode get flutterThemeMode {
    switch (themeMode.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  AppSettingsState copyWith({
    String? languageCode,
    String? themeMode,
    String? calculationMethod,
    String? madhhab,
    double? manualAdjustmentMinutes,
  }) {
    return AppSettingsState(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      madhhab: madhhab ?? this.madhhab,
      manualAdjustmentMinutes: manualAdjustmentMinutes ?? this.manualAdjustmentMinutes,
    );
  }

  factory AppSettingsState.fromSetting(AppSetting s) {
    return AppSettingsState(
      languageCode: s.languageCode,
      themeMode: s.themeMode,
      calculationMethod: s.calculationMethod,
      madhhab: s.madhhab,
      manualAdjustmentMinutes: s.manualAdjustmentMinutes,
    );
  }

  factory AppSettingsState.initial() {
    return const AppSettingsState(
      languageCode: 'en',
      themeMode: 'system',
      calculationMethod: 'muslim_world_league',
      madhhab: 'shafi',
      manualAdjustmentMinutes: 0.0,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettingsState> {
  SettingsNotifier(this._repo, [this._ref]) : super(AppSettingsState.initial()) {
    _load();
  }

  final SettingsRepository _repo;
  final Ref? _ref;

  Future<void> _load() async {
    final setting = await _repo.getSettings();
    state = AppSettingsState.fromSetting(setting);
  }

  Future<void> setLanguage(String code) async {
    state = state.copyWith(languageCode: code);
    await _repo.updateLanguage(code);
    if (_ref != null) {
      try {
        await _ref.read(notificationPreferencesProvider.notifier).syncSchedule();
      } catch (_) {}
    }
  }

  Future<void> setThemeMode(String mode) async {
    state = state.copyWith(themeMode: mode);
    await _repo.updateThemeMode(mode);
  }

  Future<void> setCalculationMethod(String method) async {
    state = state.copyWith(calculationMethod: method);
    await _repo.updateCalculationMethod(method);
  }

  Future<void> setMadhhab(String madhhab) async {
    state = state.copyWith(madhhab: madhhab);
    await _repo.updateMadhhab(madhhab);
  }

  Future<void> setManualAdjustment(double minutes) async {
    state = state.copyWith(manualAdjustmentMinutes: minutes);
    await _repo.updateManualAdjustment(minutes);
  }
}

final appSettingsProvider = StateNotifierProvider<SettingsNotifier, AppSettingsState>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repo, ref);
});
