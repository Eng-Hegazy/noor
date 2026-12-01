import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hadeethenc_entry.dart';

/// Repository for managing authentic, verified Hadith translations and
/// full-context scholarly commentary sourced from HadeethEnc.com.
///
/// Ensures compliance with all 7 HadeethEnc licensing conditions:
/// 1. Verbatim text preservation (no modification, addition, or deletion).
/// 2. Clear attribution to publisher (Rowwad Translation Center) & HadeethEnc.com.
/// 3. Documented version number.
/// 4. Complete transcript information retained (intro, matn, takhrij, grade, sharh, fawa'id).
/// 5. Official note-reporting route (info@hadeethenc.com).
/// 6. Upstream synchronization capability via release tool.
/// 7. Completely ad-free presentation.
class HadeethEncRepository {
  HadeethEncRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle {
    if (_sharedByNumber != null) {
      _byNumber.addAll(_sharedByNumber!);
      _byId.addAll(_sharedById!);
      _collection = _sharedCollection ?? _collection;
      _author = _sharedAuthor ?? _author;
      _publisher = _sharedPublisher ?? _publisher;
      _snapshotVersion = _sharedSnapshotVersion ?? _snapshotVersion;
      _snapshotDate = _sharedSnapshotDate ?? _snapshotDate;
      _licenseConditions = _sharedLicenseConditions ?? _licenseConditions;
      _officialContact = _sharedOfficialContact ?? _officialContact;
      _officialWebsite = _sharedOfficialWebsite ?? _officialWebsite;
      _initialized = true;
    }
  }

  static Map<int, HadeethEncEntry>? _sharedByNumber;
  static Map<String, HadeethEncEntry>? _sharedById;
  static String? _sharedCollection;
  static String? _sharedAuthor;
  static String? _sharedPublisher;
  static String? _sharedSnapshotVersion;
  static String? _sharedSnapshotDate;
  static List<String>? _sharedLicenseConditions;
  static String? _sharedOfficialContact;
  static String? _sharedOfficialWebsite;

  final AssetBundle _bundle;
  final Map<int, HadeethEncEntry> _byNumber = {};
  final Map<String, HadeethEncEntry> _byId = {};

  String _collection = "Imam An-Nawawi's Forty Hadiths";
  String _author = 'Imam Muhyi al-Din Yahya ibn Sharaf an-Nawawi';
  String _publisher = 'Rowwad Translation Center / HadeethEnc.com';
  String _snapshotVersion = '1.0.0';
  String _snapshotDate = '2026-10-17';
  List<String> _licenseConditions = const [];
  String _officialContact = 'info@hadeethenc.com';
  String _officialWebsite = 'https://hadeethenc.com/en/';

  bool _initialized = false;
  bool get isInitialized => _initialized;

  String get collection => _collection;
  String get author => _author;
  String get publisher => _publisher;
  String get snapshotVersion => _snapshotVersion;
  String get snapshotDate => _snapshotDate;
  List<String> get licenseConditions => _licenseConditions;
  String get officialContact => _officialContact;
  String get officialWebsite => _officialWebsite;

  /// Initializes the repository from the bundled snapshot asset or custom JSON string.
  Future<void> initialize([String? customJson]) async {
    if (_initialized && customJson == null) return;

    final String jsonString;
    if (customJson != null) {
      jsonString = customJson;
    } else {
      jsonString = await _bundle.loadString('assets/database/hadeethenc_nawawi_snapshot.json');
    }

    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    _collection = data['collection'] as String? ?? _collection;
    _author = data['author'] as String? ?? _author;
    _publisher = data['publisher'] as String? ?? _publisher;
    _snapshotVersion = data['snapshotVersion'] as String? ?? _snapshotVersion;
    _snapshotDate = data['snapshotDate'] as String? ?? _snapshotDate;
    _licenseConditions = (data['licenseConditions'] as List<dynamic>? ?? []).cast<String>();
    _officialContact = data['officialContact'] as String? ?? _officialContact;
    _officialWebsite = data['officialWebsite'] as String? ?? _officialWebsite;

    _byNumber.clear();
    _byId.clear();

    final list = data['entries'] as List<dynamic>? ?? [];
    for (final raw in list) {
      final entry = HadeethEncEntry.fromJson(raw as Map<String, dynamic>);
      _byNumber[entry.nawawiNumber] = entry;
      _byId[entry.id] = entry;
    }

    _initialized = true;

    if (customJson == null) {
      _sharedByNumber = Map.unmodifiable(_byNumber);
      _sharedById = Map.unmodifiable(_byId);
      _sharedCollection = _collection;
      _sharedAuthor = _author;
      _sharedPublisher = _publisher;
      _sharedSnapshotVersion = _snapshotVersion;
      _sharedSnapshotDate = _snapshotDate;
      _sharedLicenseConditions = _licenseConditions;
      _sharedOfficialContact = _officialContact;
      _sharedOfficialWebsite = _officialWebsite;
    }
  }

  /// Returns entry for a specific Nawawi Hadith number (1..42).
  HadeethEncEntry? getByNawawiNumber(int number) => _byNumber[number];

  /// Convenient alias for [getByNawawiNumber].
  HadeethEncEntry? getByNumber(int number) => _byNumber[number];

  /// Returns entry for a specific HadeethEnc ID.
  HadeethEncEntry? getById(String id) => _byId[id];

  /// Returns all available verified entries.
  List<HadeethEncEntry> getAllEntries() => _byNumber.values.toList();

  /// Searches the entries by title, translation text, or commentary.
  List<HadeethEncEntry> search(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) return getAllEntries();

    return _byNumber.values.where((e) {
      if (e.nawawiNumber.toString() == clean) return true;
      if (e.title.toLowerCase().contains(clean)) return true;
      if (e.hadeeth.toLowerCase().contains(clean)) return true;
      if (e.attribution.toLowerCase().contains(clean)) return true;
      if (e.explanation.toLowerCase().contains(clean)) return true;
      return false;
    }).toList();
  }
}

/// Riverpod provider for [HadeethEncRepository].
final hadeethEncRepositoryProvider = Provider<HadeethEncRepository>((ref) {
  return HadeethEncRepository();
});
