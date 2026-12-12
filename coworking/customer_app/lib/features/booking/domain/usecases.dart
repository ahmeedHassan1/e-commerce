import 'package:coworking_shared/coworking_shared.dart';

import 'package:flutter/foundation.dart';

import 'booking_repository.dart';
import 'vendor_notifier.dart';

class WatchDayBookings {
  const WatchDayBookings(this._repo);
  final BookingRepository _repo;
  Stream<List<Booking>> call(String spaceId, DateTime date) => _repo.watchDay(spaceId, date);
}

class PlaceBooking {
  const PlaceBooking(this._repo, this._vendor);
  final BookingRepository _repo;
  final VendorNotifier _vendor;

  Future<void> call(Booking booking) async {
    await _repo.place(booking);
    // The booking is already saved; a failed alert must not turn it into an error.
    try {
      await _vendor.bookingPlaced(booking);
    } catch (e) {
      debugPrint('Vendor notification failed: $e');
    }
  }
}
