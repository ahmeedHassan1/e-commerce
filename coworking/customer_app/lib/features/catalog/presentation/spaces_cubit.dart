import 'dart:async';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_exception.dart';
import '../domain/usecases.dart';

class SpacesState {
  const SpacesState({this.spaces = const [], this.query = '', this.categoryId, this.loading = true, this.error});

  final List<Space> spaces;
  final String query;
  final String? categoryId;
  final bool loading;
  final String? error;

  List<Space> get visible {
    final q = query.trim().toLowerCase();
    return [
      for (final s in spaces)
        if ((categoryId == null || s.categoryId == categoryId) && s.name.toLowerCase().contains(q)) s,
    ];
  }
}

/// Streams the spaces of one category, or every space when [categoryId] is null.
class SpacesCubit extends Cubit<SpacesState> {
  SpacesCubit(WatchSpaces watch, String? categoryId) : super(const SpacesState()) {
    // ponytail: search filters on the device; move to a Firestore query if the catalogue gets large.
    _sub = watch(categoryId: categoryId).listen(
      (s) => emit(SpacesState(spaces: s, query: state.query, categoryId: state.categoryId, loading: false)),
      onError: (Object e) => emit(SpacesState(query: state.query, categoryId: state.categoryId, loading: false, error: messageOf(e))),
    );
  }

  late final StreamSubscription<void> _sub;

  void search(String query) => emit(SpacesState(
      spaces: state.spaces, query: query, categoryId: state.categoryId, loading: state.loading, error: state.error));

  void selectCategory(String? id) =>
      emit(SpacesState(spaces: state.spaces, query: state.query, categoryId: id, loading: state.loading, error: state.error));

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
