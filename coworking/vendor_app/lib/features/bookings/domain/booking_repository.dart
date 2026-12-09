import 'package:coworking_shared/coworking_shared.dart';

abstract interface class BookingRepository {
  Stream<List<Booking>> watchForSpace(String spaceId);

  /// Bookings created while the app is running (not the existing ones).
  Stream<Booking> watchNew();
}
