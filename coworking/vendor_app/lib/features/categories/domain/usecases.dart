import 'package:coworking_shared/coworking_shared.dart';

import 'category_repository.dart';

class WatchCategories {
  const WatchCategories(this._repo);
  final CategoryRepository _repo;
  Stream<List<WorkspaceCategory>> call() => _repo.watchAll();
}

class AddCategory {
  const AddCategory(this._repo);
  final CategoryRepository _repo;
  Future<void> call(String name) => _repo.add(name.trim());
}

class RemoveCategory {
  const RemoveCategory(this._repo);
  final CategoryRepository _repo;
  Future<void> call(String id) => _repo.remove(id);
}
