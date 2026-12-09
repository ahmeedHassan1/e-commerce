import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_exception.dart';
import '../domain/space_repository.dart';
import '../domain/usecases.dart';

class AddSpaceState {
  const AddSpaceState({this.image, this.location, this.locating = false, this.saving = false, this.saved = false, this.error});

  final Uint8List? image;
  final Coordinates? location;
  final bool locating;
  final bool saving;
  final bool saved;
  final String? error;

  AddSpaceState copyWith({
    Uint8List? image,
    Coordinates? location,
    bool? locating,
    bool? saving,
    bool? saved,
    String? error,
  }) =>
      AddSpaceState(
        image: image ?? this.image,
        location: location ?? this.location,
        locating: locating ?? this.locating,
        saving: saving ?? this.saving,
        saved: saved ?? this.saved,
        error: error, // one-shot: cleared unless set again
      );
}

class AddSpaceCubit extends Cubit<AddSpaceState> {
  AddSpaceCubit(this._add, this._locate, this._categoryId) : super(const AddSpaceState()) {
    locate();
  }

  final AddSpace _add;
  final GetCurrentLocation _locate;
  final String _categoryId;

  void setImage(Uint8List bytes) => emit(state.copyWith(image: bytes));

  Future<void> locate() async {
    emit(state.copyWith(locating: true));
    try {
      emit(state.copyWith(location: await _locate(), locating: false));
    } catch (e) {
      emit(state.copyWith(locating: false, error: messageOf(e)));
    }
  }

  Future<void> submit({
    required String name,
    required String description,
    required int roomCount,
    required int seatsPerRoom,
  }) async {
    final image = state.image;
    final location = state.location;
    if (image == null) return emit(state.copyWith(error: 'Add a photo of the space.'));
    if (location == null) return emit(state.copyWith(error: 'Waiting for the device location.'));

    emit(state.copyWith(saving: true));
    try {
      await _add(NewSpace(
        name: name.trim(),
        description: description.trim(),
        image: image,
        categoryId: _categoryId,
        roomCount: roomCount,
        seatsPerRoom: seatsPerRoom,
        coordinates: location,
      ));
      emit(state.copyWith(saving: false, saved: true));
    } catch (e) {
      emit(state.copyWith(saving: false, error: messageOf(e)));
    }
  }
}
