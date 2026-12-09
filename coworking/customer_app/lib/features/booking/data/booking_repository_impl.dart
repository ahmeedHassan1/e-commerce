import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coworking_shared/coworking_shared.dart';

import '../../../core/app_exception.dart';
import '../domain/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Json> get _col => _db.collection(bookingsCollection);

  @override
  Stream<List<Booking>> watchDay(String spaceId, DateTime date) => _col
      .where('spaceId', isEqualTo: spaceId)
      .where('date', isEqualTo: dateKey(date))
      .snapshots()
      .map((s) => [for (final d in s.docs) bookingFromMap(d.data())]);

  /// The document id encodes room + date + slot, so two customers racing for
  /// the same slot cannot both succeed: the transaction sees the other's doc.
  @override
  Future<void> place(Booking booking) async {
    final ref = _col.doc(booking.id);
    try {
      await _db.runTransaction((tx) async {
        if ((await tx.get(ref)).exists) {
          throw const AppException('Someone just booked that slot. Please pick another.');
        }
        tx.set(ref, booking.toMap());
      });
    } on FirebaseException {
      throw const AppException('Could not complete the booking. Check your connection and retry.');
    }
  }
}
