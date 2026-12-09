import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coworking_shared/coworking_shared.dart';

import '../domain/space_repository.dart';

class SpaceRepositoryImpl implements SpaceRepository {
  SpaceRepositoryImpl(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Json> get _col => _db.collection(spacesCollection);

  @override
  Stream<List<Space>> watchByCategory(String categoryId) => _col
      .where('categoryId', isEqualTo: categoryId)
      .snapshots()
      .map((s) => [for (final d in s.docs) spaceFromMap(d.id, d.data())]..sort((a, b) => a.name.compareTo(b.name)));

  @override
  Future<void> add(NewSpace s) => _col.add(Space(
        id: '',
        name: s.name,
        description: s.description,
        imageBase64: base64Encode(s.image),
        categoryId: s.categoryId,
        roomCount: s.roomCount,
        seatsPerRoom: s.seatsPerRoom,
        address: s.coordinates.address,
        latitude: s.coordinates.latitude,
        longitude: s.coordinates.longitude,
      ).toMap());

  @override
  Future<void> remove(String id) async {
    final bookings = await _db.collection(bookingsCollection).where('spaceId', isEqualTo: id).get();
    final batch = _db.batch();
    for (final d in bookings.docs) {
      batch.delete(d.reference);
    }
    batch.delete(_col.doc(id));
    await batch.commit();
  }
}
