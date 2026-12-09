import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:coworking_shared/coworking_shared.dart';

import '../domain/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Json> get _col => _db.collection(bookingsCollection);

  @override
  Stream<List<Booking>> watchForSpace(String spaceId) => _col.where('spaceId', isEqualTo: spaceId).snapshots().map(
        (s) => [for (final d in s.docs) bookingFromMap(d.data())]
          ..sort((a, b) {
            final byDate = a.date.compareTo(b.date);
            if (byDate != 0) return byDate;
            final bySlot = a.slot.compareTo(b.slot);
            return bySlot != 0 ? bySlot : a.roomNumber.compareTo(b.roomNumber);
          }),
      );

  // ponytail: notifies only while the app runs. Background delivery needs FCM + a Cloud Function.
  @override
  Stream<Booking> watchNew() {
    final since = DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch;
    return _col
        .where('createdAt', isGreaterThan: since)
        .snapshots()
        // The first server snapshot is the existing data; only later additions are new bookings.
        .where((s) => !s.metadata.isFromCache)
        .skip(1)
        .expand((s) => [
              for (final c in s.docChanges)
                if (c.type == DocumentChangeType.added) bookingFromMap(c.doc.data()!),
            ]);
  }
}
