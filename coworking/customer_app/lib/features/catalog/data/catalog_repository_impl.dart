import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coworking_shared/coworking_shared.dart';

import '../domain/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._db);
  final FirebaseFirestore _db;

  @override
  Stream<List<WorkspaceCategory>> watchCategories() => _db
      .collection(categoriesCollection)
      .orderBy('name')
      .snapshots()
      .map((s) => [for (final d in s.docs) categoryFromMap(d.id, d.data())]);

  @override
  Stream<List<Space>> watchSpaces({String? categoryId}) {
    Query<Json> q = _db.collection(spacesCollection);
    if (categoryId != null) q = q.where('categoryId', isEqualTo: categoryId);
    return q.snapshots().map((s) => [for (final d in s.docs) spaceFromMap(d.id, d.data())]
      ..sort((a, b) => a.name.compareTo(b.name)));
  }
}
