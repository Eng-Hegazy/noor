import '../../domain/entities/hadith_item.dart';

/// Abstracts the Hadith data source. The V1 implementation serves only
/// the small, verified subset described in the approved content audit
/// (e.g. An-Nawawi's 40 Hadith) — this interface itself makes no
/// assumption about corpus size, so swapping in the full Sunnah.com
/// corpus later (pending their written permission) is a new
/// implementation of this interface, not a rewrite of feature code.
abstract interface class HadithContentProvider {
  Future<List<HadithItem>> getCollection(String collectionId);

  Future<HadithItem?> getByReference(String reference);
}
