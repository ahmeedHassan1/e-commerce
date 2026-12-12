import 'package:coworking_shared/coworking_shared.dart';

abstract interface class VendorNotifier {
  /// Tells the vendor a booking was made. Best effort: callers must not fail the booking on error.
  Future<void> bookingPlaced(Booking booking);
}
