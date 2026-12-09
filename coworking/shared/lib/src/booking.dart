import 'package:equatable/equatable.dart';

import 'constants.dart';

class Booking extends Equatable {
  const Booking({
    required this.spaceId,
    required this.spaceName,
    required this.roomNumber,
    required this.date,
    required this.slot,
    required this.seats,
    required this.customerId,
    required this.customerEmail,
    required this.createdAt,
  });

  final String spaceId;
  final String spaceName;
  final int roomNumber;
  final DateTime date;
  final String slot;
  final int seats;
  final String customerId;
  final String customerEmail;
  final DateTime createdAt;

  /// Deterministic document id: one room + date + slot can only exist once,
  /// so Firestore itself rejects a double booking.
  String get id => idFor(spaceId, roomNumber, date, slot);

  static String idFor(String spaceId, int roomNumber, DateTime date, String slot) =>
      '${spaceId}_${roomNumber}_${dateKey(date)}_${slot.replaceAll(':', '')}';

  @override
  List<Object> get props => [spaceId, spaceName, roomNumber, date, slot, seats, customerId, customerEmail, createdAt];
}
