import 'dart:async';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_exception.dart';
import '../domain/usecases.dart';

class SpacesState {
  const SpacesState({this.spaces = const [], this.loading = true, this.error});
  final List<Space> spaces;
  final bool loading;
  final String? error;
}

class SpacesCubit extends Cubit<SpacesState> {
  SpacesCubit(WatchSpaces watch, this._remove, String categoryId) : super(const SpacesState()) {
    _sub = watch(categoryId).listen(
      (s) => emit(SpacesState(spaces: s, loading: false)),
      onError: (Object e) => emit(SpacesState(loading: false, error: messageOf(e))),
    );
  }

  final RemoveSpace _remove;
  late final StreamSubscription<void> _sub;

  Future<void> remove(String id) async {
    try {
      await _remove(id);
    } catch (e) {
      emit(SpacesState(spaces: state.spaces, loading: false, error: messageOf(e)));
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
