import 'dart:async';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_exception.dart';
import '../domain/usecases.dart';

class CategoriesState {
  const CategoriesState({this.categories = const [], this.loading = true, this.error});
  final List<WorkspaceCategory> categories;
  final bool loading;
  final String? error;
}

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(WatchCategories watch) : super(const CategoriesState()) {
    _sub = watch().listen(
      (c) => emit(CategoriesState(categories: c, loading: false)),
      onError: (Object e) => emit(CategoriesState(loading: false, error: messageOf(e))),
    );
  }

  late final StreamSubscription<void> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
