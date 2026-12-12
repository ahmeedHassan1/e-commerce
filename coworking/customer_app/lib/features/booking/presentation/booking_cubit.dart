import 'dart:async';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_exception.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/usecases.dart';

/// Not Equatable: every emit must reach listeners so an error can repeat.
class BookingState {
  const BookingState({
    required this.space,
    required this.date,
    this.bookings = const [],
    this.room,
    this.seats = 1,
    this.slot,
    this.loading = true,
    this.submitting = false,
    this.done = false,
    this.error,
  });

  final Space space;
  final DateTime date;
  final List<Booking> bookings;
  final int? room;
  final int seats;
  final String? slot;
  final bool loading;
  final bool submitting;
  final bool done;
  final String? error;

  bool isTaken(int room, String slot) => bookings.any((b) => b.roomNumber == room && b.slot == slot);

  bool get canSubmit => room != null && slot != null && !submitting;

  BookingState copyWith({
    DateTime? date,
    List<Booking>? bookings,
    int? room,
    int? seats,
    String? slot,
    bool clearSlot = false,
    bool? loading,
    bool? submitting,
    bool? done,
    String? error, // one-shot: cleared unless set again
  }) =>
      BookingState(
        space: space,
        date: date ?? this.date,
        bookings: bookings ?? this.bookings,
        room: room ?? this.room,
        seats: seats ?? this.seats,
        slot: clearSlot ? null : (slot ?? this.slot),
        loading: loading ?? this.loading,
        submitting: submitting ?? this.submitting,
        done: done ?? this.done,
        error: error,
      );
}

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

class BookingCubit extends Cubit<BookingState> {
  BookingCubit(this._watch, this._place, Space space, this._user, {DateTime Function() clock = DateTime.now})
      : _clock = clock,
        super(BookingState(space: space, date: _dayOf(clock()))) {
    _listen();
  }

  final WatchDayBookings _watch;
  final PlaceBooking _place;
  final AppUser _user;
  final DateTime Function() _clock;
  StreamSubscription<List<Booking>>? _sub;

  /// A slot that has already started today cannot be booked.
  bool isPast(String slot) {
    final now = _clock();
    if (_dayOf(now) != state.date) return false;
    final parts = slot.split(':');
    final start = DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
    return !start.isAfter(now);
  }

  bool isUnavailable(int room, String slot) => isPast(slot) || state.isTaken(room, slot);

  void _listen() {
    _sub?.cancel();
    _sub = _watch(state.space.id, state.date).listen(
      (bookings) {
        final room = state.room;
        final slot = state.slot;
        final lostSlot = room != null && slot != null && bookings.any((b) => b.roomNumber == room && b.slot == slot && b.customerId != _user.id);
        emit(state.copyWith(
          bookings: bookings,
          loading: false,
          clearSlot: lostSlot,
          error: lostSlot ? 'Someone just booked that slot. Pick another.' : null,
        ));
      },
      onError: (Object e) => emit(state.copyWith(loading: false, error: messageOf(e))),
    );
  }

  void selectDate(DateTime date) {
    final day = _dayOf(date);
    if (day == state.date) return;
    emit(state.copyWith(date: day, bookings: const [], clearSlot: true, loading: true));
    _listen();
  }

  void selectRoom(int room) {
    final slot = state.slot;
    emit(state.copyWith(room: room, clearSlot: slot != null && isUnavailable(room, slot)));
  }

  void selectSlot(String slot) => emit(state.copyWith(slot: slot));

  void setSeats(int seats) => emit(state.copyWith(seats: seats.clamp(1, state.space.seatsPerRoom)));

  Future<void> submit() async {
    final room = state.room;
    final slot = state.slot;
    if (room == null || slot == null) return;
    emit(state.copyWith(submitting: true));
    try {
      await _place(Booking(
        spaceId: state.space.id,
        spaceName: state.space.name,
        roomNumber: room,
        date: state.date,
        slot: slot,
        seats: state.seats,
        customerId: _user.id,
        customerEmail: _user.email,
        createdAt: _clock(),
      ));
      emit(state.copyWith(submitting: false, done: true));
    } catch (e) {
      emit(state.copyWith(submitting: false, error: messageOf(e)));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
