import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Shows a system notification for every booking made while the app is running.
class BookingNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> show(Booking b) => _plugin.show(
        id: b.id.hashCode,
        title: 'New booking at ${b.spaceName}',
        body: 'Room ${b.roomNumber} · ${dateKey(b.date)} ${b.slot} · ${b.seats} seats',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('bookings', 'Bookings', importance: Importance.high, priority: Priority.high),
        ),
      );
}
