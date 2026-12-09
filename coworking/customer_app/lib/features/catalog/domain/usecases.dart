import 'package:coworking_shared/coworking_shared.dart';

import 'catalog_repository.dart';

class WatchCategories {
  const WatchCategories(this._repo);
  final CatalogRepository _repo;
  Stream<List<WorkspaceCategory>> call() => _repo.watchCategories();
}

class WatchSpaces {
  const WatchSpaces(this._repo);
  final CatalogRepository _repo;
  Stream<List<Space>> call({String? categoryId}) => _repo.watchSpaces(categoryId: categoryId);
}
