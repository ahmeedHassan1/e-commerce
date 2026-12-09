import 'dart:typed_data';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/core/app_exception.dart';
import 'package:vendor_app/features/spaces/domain/space_repository.dart';
import 'package:vendor_app/features/spaces/domain/usecases.dart';
import 'package:vendor_app/features/spaces/presentation/add_space_cubit.dart';

class FakeSpaces implements SpaceRepository {
  final added = <NewSpace>[];

  @override
  Future<void> add(NewSpace space) async => added.add(space);
  @override
  Future<void> remove(String id) async {}
  @override
  Stream<List<Space>> watchByCategory(String categoryId) => const Stream.empty();
}

class FakeLocation implements LocationProvider {
  FakeLocation({this.fail = false});
  final bool fail;

  @override
  Future<Coordinates> current() async =>
      fail ? throw const AppException('Location permission is required to register a space.') : const Coordinates(30.04, 31.23);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('location is captured automatically when the form opens', () async {
    final cubit = AddSpaceCubit(AddSpace(FakeSpaces()), GetCurrentLocation(FakeLocation()), 'cat');
    await settle();
    expect(cubit.state.location?.latitude, 30.04);
  });

  test('denied location shows an error and blocks saving', () async {
    final repo = FakeSpaces();
    final cubit = AddSpaceCubit(AddSpace(repo), GetCurrentLocation(FakeLocation(fail: true)), 'cat');
    await settle();
    expect(cubit.state.error, contains('permission'));

    cubit.setImage(Uint8List(3));
    await cubit.submit(name: 'Hub', description: 'd', roomCount: 2, seatsPerRoom: 6);
    expect(repo.added, isEmpty);
  });

  test('saves once image and location are present', () async {
    final repo = FakeSpaces();
    final cubit = AddSpaceCubit(AddSpace(repo), GetCurrentLocation(FakeLocation()), 'cat');
    await settle();
    cubit.setImage(Uint8List(3));
    await cubit.submit(name: ' Hub ', description: 'd', roomCount: 2, seatsPerRoom: 6);

    expect(cubit.state.saved, isTrue);
    expect(repo.added.single.name, 'Hub');
    expect(repo.added.single.categoryId, 'cat');
  });
}
