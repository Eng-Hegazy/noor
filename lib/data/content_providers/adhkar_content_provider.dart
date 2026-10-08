import '../../domain/entities/adhkar_item.dart';

abstract interface class AdhkarContentProvider {
  Future<List<AdhkarItem>> getByCategory(String category);
}
