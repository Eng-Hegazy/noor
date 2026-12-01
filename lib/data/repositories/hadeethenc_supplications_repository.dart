import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hadeethenc_entry.dart';

/// Repository managing the licensed subset of authentic Prophetic supplications
/// and remembrances sourced from HadeethEnc.com (مركز رواد الترجمة).
///
/// Designed to strictly comply with all 7 HadeethEnc conditions:
/// 1. Verbatim text preservation (Arabic matn, English translation, and commentary).
/// 2. Clear attribution to Rowwad Translation Center and HadeethEnc.com.
/// 3. Documented snapshot version (v1.0.0).
/// 4. Complete transcript information (takhrij, grading, sharh, fawa'id) accessible
///    via HadeethEncDetailSheet.
/// 5. Note reporting route via info@hadeethenc.com.
/// 6. Upstream synchronization capability via release tool.
/// 7. Completely ad-free presentation.
class HadeethEncSupplicationsRepository {
  HadeethEncSupplicationsRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle {
    if (_sharedByNumber != null) {
      _byNumber.addAll(_sharedByNumber!);
      _byId.addAll(_sharedById!);
      _collection = _sharedCollection ?? _collection;
      _collectionAr = _sharedCollectionAr ?? _collectionAr;
      _publisher = _sharedPublisher ?? _publisher;
      _source = _sharedSource ?? _source;
      _snapshotVersion = _sharedSnapshotVersion ?? _snapshotVersion;
      _snapshotDate = _sharedSnapshotDate ?? _snapshotDate;
      _licenseConditions = _sharedLicenseConditions ?? _licenseConditions;
      _officialContact = _sharedOfficialContact ?? _officialContact;
      _officialWebsite = _sharedOfficialWebsite ?? _officialWebsite;
      _clarificationNote = _sharedClarificationNote ?? _clarificationNote;
      _initialized = true;
    }
  }

  static Map<int, HadeethEncEntry>? _sharedByNumber;
  static Map<String, HadeethEncEntry>? _sharedById;
  static String? _sharedCollection;
  static String? _sharedCollectionAr;
  static String? _sharedPublisher;
  static String? _sharedSource;
  static String? _sharedSnapshotVersion;
  static String? _sharedSnapshotDate;
  static List<String>? _sharedLicenseConditions;
  static String? _sharedOfficialContact;
  static String? _sharedOfficialWebsite;
  static String? _sharedClarificationNote;

  final AssetBundle _bundle;
  final Map<int, HadeethEncEntry> _byNumber = {};
  final Map<String, HadeethEncEntry> _byId = {};

  String _collection = 'HadeethEnc Verified Prophetic Supplications';
  String _collectionAr = 'أدعية وأذكار نبوية موثقة من موسوعة الأحاديث النبوية';
  String _publisher = 'Rowwad Translation Center / HadeethEnc.com';
  String _source = 'HadeethEnc.com (موسوعة الأحاديث النبوية)';
  String _snapshotVersion = '1.0.0';
  String _snapshotDate = '2026-10-17';
  List<String> _licenseConditions = const [];
  String _officialContact = 'info@hadeethenc.com';
  String _officialWebsite = 'https://hadeethenc.com/en/';
  String _clarificationNote = '';

  bool _initialized = false;
  bool get isInitialized => _initialized;

  String get collection => _collection;
  String get collectionAr => _collectionAr;
  String get publisher => _publisher;
  String get source => _source;
  String get snapshotVersion => _snapshotVersion;
  String get snapshotDate => _snapshotDate;
  List<String> get licenseConditions => _licenseConditions;
  String get officialContact => _officialContact;
  String get officialWebsite => _officialWebsite;
  String get clarificationNote => _clarificationNote;

  /// Initializes the repository from the bundled snapshot asset or custom JSON string.
  Future<void> initialize([String? customJson]) async {
    if (_initialized && customJson == null) return;

    final String jsonString;
    if (customJson != null) {
      jsonString = customJson;
    } else {
      jsonString = await _bundle.loadString('assets/database/hadeethenc_supplications_snapshot.json');
    }

    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    _collection = data['collection'] as String? ?? _collection;
    _collectionAr = data['collectionAr'] as String? ?? _collectionAr;
    _publisher = data['publisher'] as String? ?? _publisher;
    _source = data['source'] as String? ?? _source;
    _snapshotVersion = data['snapshotVersion'] as String? ?? _snapshotVersion;
    _snapshotDate = data['snapshotDate'] as String? ?? _snapshotDate;
    _licenseConditions = (data['licenseConditions'] as List<dynamic>? ?? []).cast<String>();
    _officialContact = data['officialContact'] as String? ?? _officialContact;
    _officialWebsite = data['officialWebsite'] as String? ?? _officialWebsite;
    _clarificationNote = data['clarificationNote'] as String? ?? _clarificationNote;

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
      _sharedCollectionAr = _collectionAr;
      _sharedPublisher = _publisher;
      _sharedSource = _source;
      _sharedSnapshotVersion = _snapshotVersion;
      _sharedSnapshotDate = _snapshotDate;
      _sharedLicenseConditions = _licenseConditions;
      _sharedOfficialContact = _officialContact;
      _sharedOfficialWebsite = _officialWebsite;
      _sharedClarificationNote = _clarificationNote;
    }
  }

  /// Returns entry for a specific supplication index (1..21).
  HadeethEncEntry? getByNumber(int number) => _byNumber[number];

  /// Returns entry for a specific HadeethEnc ID.
  HadeethEncEntry? getById(String id) => _byId[id];

  /// Returns all 21 available verified entries.
  List<HadeethEncEntry> getAllEntries() => _byNumber.values.toList();

  /// Returns entries that are exact matches to NOOR's Hisn al-Muslim adhkar.
  List<HadeethEncEntry> getExactMatches() =>
      _byNumber.values.where((e) => e.matchClassification == 'EXACT_MATCH').toList();

  /// Returns entries that are related variants or phrasing overlaps.
  List<HadeethEncEntry> getRelatedVariants() =>
      _byNumber.values.where((e) => e.matchClassification != 'EXACT_MATCH' && e.matchClassification != 'SEPARATE_ITEM').toList();

  /// Returns standalone authentic supplications from HadeethEnc not in NOOR's 28 adhkar.
  List<HadeethEncEntry> getSeparateItems() =>
      _byNumber.values.where((e) => e.matchClassification == 'SEPARATE_ITEM').toList();

  /// Searches the entries by title, translation text, or Arabic matn.
  List<HadeethEncEntry> search(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) return getAllEntries();

    final cleanNoDiacritics = clean.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');

    return _byNumber.values.where((e) {
      if (e.nawawiNumber.toString() == clean) return true;
      if (e.id == clean) return true;
      if (e.title.toLowerCase().contains(clean)) return true;
      if (e.hadeeth.toLowerCase().contains(clean)) return true;
      final cleanHadeethAr = e.hadeethAr.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
      if (cleanHadeethAr.contains(cleanNoDiacritics)) return true;
      if (e.attribution.toLowerCase().contains(clean)) return true;
      if (e.explanation.toLowerCase().contains(clean)) return true;
      if (e.matchedNoorId.toLowerCase().contains(clean)) return true;
      return false;
    }).toList();
  }
}

/// Riverpod provider for [HadeethEncSupplicationsRepository].
final hadeethEncSupplicationsRepositoryProvider = Provider<HadeethEncSupplicationsRepository>((ref) {
  return HadeethEncSupplicationsRepository();
});
