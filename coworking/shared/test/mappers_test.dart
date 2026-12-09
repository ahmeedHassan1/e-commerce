import 'package:coworking_shared/coworking_shared.dart';
import 'package:test/test.dart';

void main() {
  test('booking round-trips through its map', () {
    final b = Booking(
      spaceId: 's1',
      spaceName: 'Hub',
      roomNumber: 2,
      date: DateTime(2026, 12, 10),
      slot: '11:00',
      seats: 4,
      customerId: 'u1',
      customerEmail: 'a@b.c',
      createdAt: DateTime.fromMillisecondsSinceEpoch(1000),
    );
    expect(bookingFromMap(b.toMap()), b);
  });

  test('same room/date/slot gives the same id, different slot does not', () {
    final d = DateTime(2026, 12, 10);
    expect(Booking.idFor('s', 1, d, '09:00'), Booking.idFor('s', 1, d, '09:00'));
    expect(Booking.idFor('s', 1, d, '09:00'), isNot(Booking.idFor('s', 1, d, '11:00')));
  });

  test('space round-trips through its map', () {
    const s = Space(
      id: 'x', name: 'Hub', description: 'd', imageBase64: 'abc', categoryId: 'c',
      roomCount: 3, seatsPerRoom: 6, latitude: 30.1, longitude: 31.2, address: 'Tahrir Square, Cairo',
    );
    expect(spaceFromMap('x', s.toMap()), s);
  });

  test('a venue saved without an address falls back to coordinates', () {
    final m = const Space(
      id: 'x', name: 'Hub', description: 'd', imageBase64: 'abc', categoryId: 'c',
      roomCount: 3, seatsPerRoom: 6, latitude: 30.1, longitude: 31.2,
    ).toMap()..remove('address');
    expect(spaceFromMap('x', m).locationLabel, '30.1000, 31.2000');
  });
}
