import 'package:equatable/equatable.dart';

class Space extends Equatable {
  const Space({
    required this.id,
    required this.name,
    required this.description,
    required this.imageBase64,
    required this.categoryId,
    required this.roomCount,
    required this.seatsPerRoom,
    required this.latitude,
    required this.longitude,
    this.address = '',
  });

  final String id;
  final String name;
  final String description;
  final String imageBase64;
  final String categoryId;
  final int roomCount;
  final int seatsPerRoom;
  final double latitude;
  final double longitude;

  /// Street address from reverse geocoding; empty when it could not be resolved.
  final String address;

  /// What to show the user: the address when known, otherwise the raw coordinates.
  String get locationLabel =>
      address.isNotEmpty ? address : '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  @override
  List<Object> get props => [id, name, description, imageBase64, categoryId, roomCount, seatsPerRoom, latitude, longitude, address];
}
