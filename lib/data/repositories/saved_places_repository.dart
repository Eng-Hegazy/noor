import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/database_providers.dart';
import '../database/drift/noor_database.dart';
import '../models/saved_place.dart';

final savedPlacesRepositoryProvider = Provider<SavedPlacesRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return SavedPlacesRepository(db);
});

final savedPlacesProvider =
    StateNotifierProvider<SavedPlacesNotifier, List<SavedPlace>>((ref) {
  final repo = ref.watch(savedPlacesRepositoryProvider);
  return SavedPlacesNotifier(repo);
});

class SavedPlacesRepository {
  SavedPlacesRepository(this._db, {SharedPreferences? prefs}) : _prefs = prefs;

  final NoorDatabase _db;
  final SharedPreferences? _prefs;

  static const String _prefKey = 'noor_saved_places_v1';
  bool _initialized = false;

  Future<void> _ensureInit() async {
    if (_initialized || NoorDatabase.auxiliaryTablesCreated) {
      _initialized = true;
      return;
    }
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS saved_places (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          name_arabic TEXT NOT NULL,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          timezone_id TEXT NOT NULL,
          is_default INTEGER NOT NULL DEFAULT 0,
          place_type TEXT NOT NULL DEFAULT 'custom'
        )
      ''');
    } catch (_) {}
    _initialized = true;
  }

  Future<List<SavedPlace>> getPlaces() async {
    await _ensureInit();
    try {
      final rows = await _db.customSelect(
        'SELECT id, name, name_arabic, latitude, longitude, timezone_id, is_default, place_type FROM saved_places',
      ).get();

      if (rows.isNotEmpty) {
        return rows.map((r) {
          return SavedPlace(
            id: r.data['id'] as String,
            name: r.data['name'] as String,
            nameArabic: r.data['name_arabic'] as String? ?? r.data['name'] as String,
            latitude: (r.data['latitude'] as num).toDouble(),
            longitude: (r.data['longitude'] as num).toDouble(),
            timezoneId: r.data['timezone_id'] as String,
            isDefault: (r.data['is_default'] as int) == 1,
            placeType: SavedPlaceType.values.firstWhere(
              (e) => e.name == r.data['place_type'],
              orElse: () => SavedPlaceType.custom,
            ),
          );
        }).toList();
      }
    } catch (_) {}

    // Fallback: check SharedPreferences
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_prefKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final list = (jsonDecode(jsonStr) as List)
            .map((e) => SavedPlace.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        return list;
      } catch (_) {}
    }

    return defaultPlaces;
  }

  Future<void> savePlace(SavedPlace place) async {
    await _ensureInit();
    try {
      final isDef = place.isDefault ? 1 : 0;
      await _db.customStatement('''
        INSERT INTO saved_places (id, name, name_arabic, latitude, longitude, timezone_id, is_default, place_type)
        VALUES (
          '${place.id}',
          '${place.name.replaceAll("'", "''")}',
          '${place.nameArabic.replaceAll("'", "''")}',
          ${place.latitude},
          ${place.longitude},
          '${place.timezoneId}',
          $isDef,
          '${place.placeType.name}'
        )
        ON CONFLICT(id) DO UPDATE SET
          name = '${place.name.replaceAll("'", "''")}',
          name_arabic = '${place.nameArabic.replaceAll("'", "''")}',
          latitude = ${place.latitude},
          longitude = ${place.longitude},
          timezone_id = '${place.timezoneId}',
          is_default = $isDef,
          place_type = '${place.placeType.name}'
      ''');
    } catch (_) {}

    final current = await getPlaces();
    final index = current.indexWhere((p) => p.id == place.id);
    if (index >= 0) {
      current[index] = place;
    } else {
      current.add(place);
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(current.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> deletePlace(String id) async {
    await _ensureInit();
    try {
      await _db.customStatement("DELETE FROM saved_places WHERE id = '$id'");
    } catch (_) {}

    final current = await getPlaces();
    current.removeWhere((p) => p.id == id);
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _prefKey,
      jsonEncode(current.map((e) => e.toJson()).toList()),
    );
  }

  static List<SavedPlace> get defaultPlaces => const [
        SavedPlace(
          id: 'place_makkah',
          name: 'Makkah Al-Mukarramah',
          nameArabic: 'مكة المكرمة',
          latitude: 21.4225,
          longitude: 39.8262,
          timezoneId: 'Asia/Riyadh',
          isDefault: true,
          placeType: SavedPlaceType.home,
        ),
        SavedPlace(
          id: 'place_madinah',
          name: 'Al-Madinah Al-Munawwarah',
          nameArabic: 'المدينة المنورة',
          latitude: 24.4672,
          longitude: 39.6111,
          timezoneId: 'Asia/Riyadh',
          isDefault: false,
          placeType: SavedPlaceType.travel,
        ),
        SavedPlace(
          id: 'place_cairo',
          name: 'Cairo',
          nameArabic: 'القاهرة',
          latitude: 30.0444,
          longitude: 31.2357,
          timezoneId: 'Africa/Cairo',
          isDefault: false,
          placeType: SavedPlaceType.work,
        ),
      ];
}

class SavedPlacesNotifier extends StateNotifier<List<SavedPlace>> {
  SavedPlacesNotifier(this._repo) : super(SavedPlacesRepository.defaultPlaces) {
    _load();
  }

  final SavedPlacesRepository _repo;

  Future<void> _load() async {
    final places = await _repo.getPlaces();
    state = places;
  }

  Future<void> addOrUpdatePlace(SavedPlace place) async {
    await _repo.savePlace(place);
    await _load();
  }

  Future<void> removePlace(String id) async {
    await _repo.deletePlace(id);
    await _load();
  }
}
