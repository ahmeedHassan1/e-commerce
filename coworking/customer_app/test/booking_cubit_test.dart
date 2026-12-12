import 'dart:async';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:customer_app/core/app_exception.dart';
import 'package:customer_app/features/auth/domain/auth_repository.dart';
import 'package:customer_app/features/booking/domain/booking_repository.dart';
import 'package:customer_app/features/booking/domain/usecases.dart';
import 'package:customer_app/features/booking/domain/vendor_notifier.dart';
import 'package:customer_app/features/booking/presentation/booking_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeBookingRepository implements BookingRepository {
  final controller = StreamController<List<Booking>>.broadcast();
  final placed = <Booking>[];
  bool conflict = false;

  @override
  Stream<List<Booking>> watchDay(String spaceId, DateTime date) => controller.stream;

  @override
  Future<void> place(Booking booking) async {
    if (conflict) throw const AppException('Someone just booked that slot. Please pick another.');
    placed.add(booking);
  }
}

class FakeVendorNotifier implements VendorNotifier {
  final sent = <Booking>[];
  bool fail = false;

  @override
  Future<void> bookingPlaced(Booking booking) async {
    if (fail) throw Exception('offline');
    sent.add(booking);
  }
}

const space = Space(
  id: 's1', name: 'Hub', description: '', imageBase64: '', categoryId: 'c',
  roomCount: 3, seatsPerRoom: 4, latitude: 0, longitude: 0,
);
const user = AppUser(id: 'u1', email: 'u@x.com');

Booking bookingOf(int room, String slot, DateTime date, {String customerId = 'u2'}) => Booking(
      spaceId: 's1', spaceName: 'Hub', roomNumber: room, date: date, slot: slot,
      seats: 1, customerId: customerId, customerEmail: 'o@x.com', createdAt: DateTime(2026),
    );

void main() {
  late FakeBookingRepository repo;
  late FakeVendorNotifier vendor;
  late BookingCubit cubit;
  final now = DateTime(2026, 12, 9, 10, 30);

  setUp(() {
    repo = FakeBookingRepository();
    vendor = FakeVendorNotifier();
    cubit = BookingCubit(WatchDayBookings(repo), PlaceBooking(repo, vendor), space, user, clock: () => now);
  });
  tearDown(() => cubit.close());

  test('slots that already started today are unavailable', () {
    expect(cubit.isPast('09:00'), isTrue);
    expect(cubit.isPast('11:00'), isFalse);
    cubit.selectDate(DateTime(2026, 12, 10));
    expect(cubit.isPast('09:00'), isFalse);
  });

  test('a slot booked by someone else in real time is dropped from my selection', () async {
    cubit
      ..selectRoom(2)
      ..selectSlot('13:00');
    repo.controller.add([bookingOf(2, '13:00', cubit.state.date)]);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.slot, isNull);
    expect(cubit.state.error, isNotNull);
    expect(cubit.isUnavailable(2, '13:00'), isTrue);
    expect(cubit.isUnavailable(1, '13:00'), isFalse);
  });

  test('seats are clamped to the room capacity', () {
    cubit.setSeats(99);
    expect(cubit.state.seats, 4);
    cubit.setSeats(0);
    expect(cubit.state.seats, 1);
  });

  test('submit places the booking for the signed-in user', () async {
    cubit
      ..selectRoom(1)
      ..selectSlot('15:00')
      ..setSeats(3);
    await cubit.submit();

    expect(cubit.state.done, isTrue);
    final b = repo.placed.single;
    expect([b.roomNumber, b.slot, b.seats, b.customerId], [1, '15:00', 3, 'u1']);
  });

  test('a lost race surfaces the error and does not finish', () async {
    repo.conflict = true;
    cubit
      ..selectRoom(1)
      ..selectSlot('15:00');
    await cubit.submit();

    expect(cubit.state.done, isFalse);
    expect(cubit.state.submitting, isFalse);
    expect(cubit.state.error, contains('Someone just booked'));
  });

  test('the vendor is notified after a booking, and a failed alert does not fail it', () async {
    cubit
      ..selectRoom(1)
      ..selectSlot('13:00');
    vendor.fail = true;
    await cubit.submit();
    expect(cubit.state.done, isTrue);
    expect(repo.placed, hasLength(1));

    vendor.fail = false;
    cubit.selectSlot('15:00');
    await cubit.submit();
    await Future<void>.delayed(Duration.zero);
    expect(vendor.sent, hasLength(1));
  });

  test('my own booking showing up in the live stream is not reported as a lost race', () async {
    cubit
      ..selectRoom(2)
      ..selectSlot('13:00');
    repo.controller.add([bookingOf(2, '13:00', cubit.state.date, customerId: 'u1')]);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.error, isNull);
    expect(cubit.state.slot, '13:00');
  });
}
