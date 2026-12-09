import 'package:coworking_shared/coworking_shared.dart';

abstract interface class CatalogRepository {
  Stream<List<WorkspaceCategory>> watchCategories();

  /// All spaces, or only those of [categoryId].
  Stream<List<Space>> watchSpaces({String? categoryId});
}
