import 'dart:typed_data';

import 'package:coworking_shared/coworking_shared.dart';

class NewSpace {
  const NewSpace({
    required this.name,
    required this.description,
    required this.image,
    required this.categoryId,
    required this.roomCount,
    required this.seatsPerRoom,
    required this.coordinates,
  });

  final String name;
  final String description;
  final Uint8List image;
  final String categoryId;
  final int roomCount;
  final int seatsPerRoom;
  final Coordinates coordinates;
}

class Coordinates {
  const Coordinates(this.latitude, this.longitude, {this.address = ''});
  final double latitude;
  final double longitude;
  final String address;
}

abstract interface class SpaceRepository {
  Stream<List<Space>> watchByCategory(String categoryId);
  Future<void> add(NewSpace space);

  /// Also removes the space's bookings.
  Future<void> remove(String id);
}

abstract interface class LocationProvider {
  /// Throws [AppException] when the service is off or permission is denied.
  Future<Coordinates> current();
}
