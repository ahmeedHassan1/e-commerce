import 'dart:async';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_exception.dart';
import '../domain/usecases.dart';

class BookingsState {
  const BookingsState({this.bookings = const [], this.loading = true, this.error});
  final List<Booking> bookings;
  final bool loading;
  final String? error;
}

class BookingsCubit extends Cubit<BookingsState> {
  BookingsCubit(WatchSpaceBookings watch, String spaceId) : super(const BookingsState()) {
    _sub = watch(spaceId).listen(
      (b) => emit(BookingsState(bookings: b, loading: false)),
      onError: (Object e) => emit(BookingsState(loading: false, error: messageOf(e))),
    );
  }

  late final StreamSubscription<void> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
