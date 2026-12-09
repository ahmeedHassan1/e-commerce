import 'package:coworking_shared/coworking_shared.dart';

abstract interface class BookingRepository {
  /// Live bookings of one space on one day (all rooms).
  Stream<List<Booking>> watchDay(String spaceId, DateTime date);

  /// Throws [AppException] if the room/date/slot was taken in the meantime.
  Future<void> place(Booking booking);
}
