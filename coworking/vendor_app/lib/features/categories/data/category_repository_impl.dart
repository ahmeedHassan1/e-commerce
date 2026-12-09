import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coworking_shared/coworking_shared.dart';

import '../../../core/app_exception.dart';
import '../domain/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Json> get _col => _db.collection(categoriesCollection);

  @override
  Stream<List<WorkspaceCategory>> watchAll() => _col
      .orderBy('name')
      .snapshots()
      .map((s) => [for (final d in s.docs) categoryFromMap(d.id, d.data())]);

  @override
  Future<void> add(String name) => _col.add(WorkspaceCategory(id: '', name: name).toMap());

  @override
  Future<void> remove(String id) async {
    final used = await _db.collection(spacesCollection).where('categoryId', isEqualTo: id).limit(1).get();
    if (used.docs.isNotEmpty) throw const AppException('Remove the spaces in this category first.');
    await _col.doc(id).delete();
  }
}
