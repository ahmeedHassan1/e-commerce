import 'package:coworking_shared/coworking_shared.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Booking alerts. While the app is open they come from the Firestore listener and are shown here;
/// when it is backgrounded or closed they arrive as FCM pushes on [topic] and the system shows them.
class BookingNotifier {
  static const topic = 'vendor';
  static const channelId = 'bookings';
  static const _channel = AndroidNotificationChannel(channelId, 'Bookings', importance: Importance.high);

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    // Pushes name this channel, so it must exist before the first one arrives.
    await android?.createNotificationChannel(_channel);
    await FirebaseMessaging.instance.subscribeToTopic(topic);
  }

  Future<void> show(Booking b) => _plugin.show(
        id: b.id.hashCode,
        title: 'New booking at ${b.spaceName}',
        body: 'Room ${b.roomNumber} · ${dateKey(b.date)} ${b.slot} · ${b.seats} seats',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(channelId, 'Bookings', importance: Importance.high, priority: Priority.high),
        ),
      );
}
