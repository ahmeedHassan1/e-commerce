import 'package:coworking_shared/coworking_shared.dart';

abstract interface class CategoryRepository {
  Stream<List<WorkspaceCategory>> watchAll();
  Future<void> add(String name);

  /// Throws [AppException] while spaces still belong to the category.
  Future<void> remove(String id);
}
