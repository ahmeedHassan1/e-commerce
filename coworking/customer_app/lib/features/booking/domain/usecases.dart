import 'package:coworking_shared/coworking_shared.dart';

import 'booking_repository.dart';

class WatchDayBookings {
  const WatchDayBookings(this._repo);
  final BookingRepository _repo;
  Stream<List<Booking>> call(String spaceId, DateTime date) => _repo.watchDay(spaceId, date);
}

class PlaceBooking {
  const PlaceBooking(this._repo);
  final BookingRepository _repo;
  Future<void> call(Booking booking) => _repo.place(booking);
}
