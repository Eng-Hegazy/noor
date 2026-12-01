import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

final familyProfilesRepositoryProvider = Provider<FamilyProfilesRepository>((ref) {
  return FamilyProfilesRepository();
});

final familyProfilesProvider =
    StateNotifierProvider<FamilyProfilesNotifier, List<UserProfile>>((ref) {
  final repo = ref.watch(familyProfilesRepositoryProvider);
  return FamilyProfilesNotifier(repo);
});

class FamilyProfilesRepository {
  FamilyProfilesRepository({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;
  static const String _profilesKey = 'noor_family_profiles_v1';
  static const String _activeProfileKey = 'noor_active_profile_id_v1';

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<UserProfile>> getProfiles() async {
    final prefs = await _getPrefs();
    final jsonStr = prefs.getString(_profilesKey);
    final activeId = prefs.getString(_activeProfileKey) ?? UserProfile.defaultProfile.id;

    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final list = (jsonDecode(jsonStr) as List)
            .map((e) => UserProfile.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        return list.map((p) => p.copyWith(isCurrent: p.id == activeId)).toList();
      } catch (_) {}
    }

    final initial = [UserProfile.defaultProfile];
    await saveProfiles(initial, activeId);
    return initial;
  }

  Future<void> saveProfiles(List<UserProfile> profiles, String activeId) async {
    final prefs = await _getPrefs();
    await prefs.setString(_activeProfileKey, activeId);
    await prefs.setString(
      _profilesKey,
      jsonEncode(profiles.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addProfile(String name) async {
    final profiles = await getProfiles();
    final newP = UserProfile(
      id: 'profile_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      isCurrent: false,
      createdAt: DateTime.now(),
    );
    profiles.add(newP);
    final active = profiles.firstWhere((p) => p.isCurrent, orElse: () => profiles.first);
    await saveProfiles(profiles, active.id);
  }

  Future<void> switchProfile(String id) async {
    final profiles = await getProfiles();
    await saveProfiles(profiles, id);
  }

  Future<void> deleteProfile(String id) async {
    final profiles = await getProfiles();
    if (profiles.length <= 1) return; // Keep at least one profile
    profiles.removeWhere((p) => p.id == id);
    final active = profiles.first;
    await saveProfiles(profiles, active.id);
  }
}

class FamilyProfilesNotifier extends StateNotifier<List<UserProfile>> {
  FamilyProfilesNotifier(this._repo) : super([UserProfile.defaultProfile]) {
    _load();
  }

  final FamilyProfilesRepository _repo;

  Future<void> _load() async {
    final list = await _repo.getProfiles();
    state = list;
  }

  Future<void> add(String name) async {
    await _repo.addProfile(name);
    await _load();
  }

  Future<void> select(String id) async {
    await _repo.switchProfile(id);
    await _load();
  }

  Future<void> remove(String id) async {
    await _repo.deleteProfile(id);
    await _load();
  }
}
