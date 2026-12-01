import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';
import '../models/home_card_item.dart';

final homeConfigRepositoryProvider = Provider<HomeConfigRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return HomeConfigRepository(db);
});

final homeCardConfigsProvider =
    StateNotifierProvider<HomeConfigNotifier, List<HomeCardConfig>>((ref) {
  final repo = ref.watch(homeConfigRepositoryProvider);
  return HomeConfigNotifier(repo);
});

class HomeConfigRepository {
  HomeConfigRepository(this._db, {SharedPreferences? prefs}) : _prefs = prefs;

  final NoorDatabase _db;
  final SharedPreferences? _prefs;

  static const String _prefKey = 'noor_home_card_configs_v1';
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized || NoorDatabase.auxiliaryTablesCreated) {
      _initialized = true;
      return;
    }
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS home_card_configs (
          type TEXT PRIMARY KEY,
          display_order INTEGER NOT NULL,
          is_visible INTEGER NOT NULL DEFAULT 1
        )
      ''');
    } catch (_) {}
    _initialized = true;
  }

  Future<List<HomeCardConfig>> getConfigs() async {
    await _ensureInit();
    try {
      final rows = await _db.customSelect(
        'SELECT type, display_order, is_visible FROM home_card_configs ORDER BY display_order ASC',
      ).get();

      if (rows.isNotEmpty) {
        final configs = rows.map((r) {
          final typeStr = r.data['type'] as String;
          final order = r.data['display_order'] as int;
          final isVisible = (r.data['is_visible'] as int) == 1;
          final type = HomeCardType.values.firstWhere(
            (e) => e.name == typeStr,
            orElse: () => HomeCardType.prayerTimeline,
          );
          return HomeCardConfig(type: type, order: order, isVisible: isVisible);
        }).toList();

        // Ensure all known types exist
        for (final def in HomeCardConfig.defaultConfigs) {
          if (!configs.any((c) => c.type == def.type)) {
            configs.add(def.copyWith(order: configs.length));
          }
        }
        configs.sort((a, b) => a.order.compareTo(b.order));
        return configs;
      }
    } catch (_) {}

    // Fallback: check SharedPreferences
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_prefKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final list = (jsonDecode(jsonStr) as List)
            .map((e) => HomeCardConfig.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        list.sort((a, b) => a.order.compareTo(b.order));
        return list;
      } catch (_) {}
    }

    return HomeCardConfig.defaultConfigs;
  }

  Future<void> saveConfigs(List<HomeCardConfig> configs) async {
    await _ensureInit();
    try {
      for (int i = 0; i < configs.length; i++) {
        final c = configs[i];
        final order = i;
        final isVis = c.isVisible ? 1 : 0;
        await _db.customStatement('''
          INSERT INTO home_card_configs (type, display_order, is_visible)
          VALUES ('${c.type.name}', $order, $isVis)
          ON CONFLICT(type) DO UPDATE SET
            display_order = $order,
            is_visible = $isVis
        ''');
      }
    } catch (_) {}

    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(configs.map((e) => e.toJson()).toList()),
    );
  }
}

class HomeConfigNotifier extends StateNotifier<List<HomeCardConfig>> {
  HomeConfigNotifier(this._repo) : super(HomeCardConfig.defaultConfigs) {
    _load();
  }

  final HomeConfigRepository _repo;

  Future<void> _load() async {
    final configs = await _repo.getConfigs();
    state = configs;
  }

  Future<void> toggleCardVisibility(HomeCardType type) async {
    state = state.map((c) {
      if (c.type == type) {
        return c.copyWith(isVisible: !c.isVisible);
      }
      return c;
    }).toList();
    await _repo.saveConfigs(state);
  }

  Future<void> reorderCards(int oldIndex, int newIndex) async {
    var index = newIndex;
    if (oldIndex < index) {
      index -= 1;
    }
    final items = List<HomeCardConfig>.from(state);
    final item = items.removeAt(oldIndex);
    items.insert(index, item);

    final updated = <HomeCardConfig>[];
    for (int i = 0; i < items.length; i++) {
      updated.add(items[i].copyWith(order: i));
    }
    state = updated;
    await _repo.saveConfigs(state);
  }

  Future<void> resetToDefaults() async {
    state = HomeCardConfig.defaultConfigs;
    await _repo.saveConfigs(state);
  }
}
