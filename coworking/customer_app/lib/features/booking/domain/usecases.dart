import 'package:coworking_shared/coworking_shared.dart';

import 'dart:async';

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
    // The booking is saved; the alert is best effort and must not make the customer wait or fail.
    unawaited(_vendor.bookingPlaced(booking).catchError((Object e) => debugPrint('Vendor notification failed: $e')));
  }
}
