import 'dart:async';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_exception.dart';
import '../domain/usecases.dart';

/// Not Equatable on purpose: every emit must reach listeners, so the same
/// error can be shown twice in a row.
class CategoriesState {
  const CategoriesState({this.categories = const [], this.loading = true, this.error});
  final List<WorkspaceCategory> categories;
  final bool loading;
  final String? error;
}

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(WatchCategories watch, this._add, this._remove) : super(const CategoriesState()) {
    _sub = watch().listen(
      (c) => emit(CategoriesState(categories: c, loading: false)),
      onError: (Object e) => emit(CategoriesState(loading: false, error: messageOf(e))),
    );
  }

  final AddCategory _add;
  final RemoveCategory _remove;
  late final StreamSubscription<void> _sub;

  Future<void> add(String name) => _run(() => _add(name));
  Future<void> remove(String id) => _run(() => _remove(id));

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      emit(CategoriesState(categories: state.categories, loading: false, error: messageOf(e)));
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
