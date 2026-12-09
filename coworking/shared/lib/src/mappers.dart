import 'booking.dart';
import 'constants.dart';
import 'space.dart';
import 'workspace_category.dart';

typedef Json = Map<String, dynamic>;

WorkspaceCategory categoryFromMap(String id, Json m) => WorkspaceCategory(id: id, name: m['name'] as String);

extension CategoryMap on WorkspaceCategory {
  Json toMap() => {'name': name};
}

Space spaceFromMap(String id, Json m) => Space(
      id: id,
      name: m['name'] as String,
      description: m['description'] as String,
      imageBase64: m['imageBase64'] as String,
      categoryId: m['categoryId'] as String,
      roomCount: m['roomCount'] as int,
      seatsPerRoom: m['seatsPerRoom'] as int,
      latitude: (m['latitude'] as num).toDouble(),
      longitude: (m['longitude'] as num).toDouble(),
      address: m['address'] as String? ?? '',
    );

extension SpaceMap on Space {
  Json toMap() => {
        'name': name,
        'nameLower': name.toLowerCase(),
        'description': description,
        'imageBase64': imageBase64,
        'categoryId': categoryId,
        'roomCount': roomCount,
        'seatsPerRoom': seatsPerRoom,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
      };
}

Booking bookingFromMap(Json m) => Booking(
      spaceId: m['spaceId'] as String,
      spaceName: m['spaceName'] as String,
      roomNumber: m['roomNumber'] as int,
      date: DateTime.parse(m['date'] as String),
      slot: m['slot'] as String,
      seats: m['seats'] as int,
      customerId: m['customerId'] as String,
      customerEmail: m['customerEmail'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(m['createdAt'] as int),
    );

extension BookingMap on Booking {
  Json toMap() => {
        'spaceId': spaceId,
        'spaceName': spaceName,
        'roomNumber': roomNumber,
        'date': dateKey(date),
        'slot': slot,
        'seats': seats,
        'customerId': customerId,
        'customerEmail': customerEmail,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };
}
