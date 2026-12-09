import 'package:coworking_shared/coworking_shared.dart';

import 'space_repository.dart';

class WatchSpaces {
  const WatchSpaces(this._repo);
  final SpaceRepository _repo;
  Stream<List<Space>> call(String categoryId) => _repo.watchByCategory(categoryId);
}

class AddSpace {
  const AddSpace(this._repo);
  final SpaceRepository _repo;
  Future<void> call(NewSpace space) => _repo.add(space);
}

class RemoveSpace {
  const RemoveSpace(this._repo);
  final SpaceRepository _repo;
  Future<void> call(String id) => _repo.remove(id);
}

class GetCurrentLocation {
  const GetCurrentLocation(this._provider);
  final LocationProvider _provider;
  Future<Coordinates> call() => _provider.current();
}
