import 'package:coworking_shared/coworking_shared.dart';

import 'booking_repository.dart';

class WatchSpaceBookings {
  const WatchSpaceBookings(this._repo);
  final BookingRepository _repo;
  Stream<List<Booking>> call(String spaceId) => _repo.watchForSpace(spaceId);
}

class WatchNewBookings {
  const WatchNewBookings(this._repo);
  final BookingRepository _repo;
  Stream<Booking> call() => _repo.watchNew();
}
