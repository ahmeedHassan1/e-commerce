import 'dart:convert';

import 'package:coworking_shared/coworking_shared.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

import '../domain/vendor_notifier.dart';

/// Pushes to the vendor app's FCM topic straight from the device (no server).
/// The service-account key ships in the APK, so it only holds the FCM sender role.
class FcmVendorNotifier implements VendorNotifier {
  static const _keyAsset = 'assets/fcm_service_account.json';
  static const _topic = 'vendor'; // must match the vendor app's subscription
  static const _channelId = 'bookings';

  AutoRefreshingAuthClient? _client;
  late final Future<Map<String, dynamic>> _key =
      rootBundle.loadString(_keyAsset).then((s) => jsonDecode(s) as Map<String, dynamic>);

  Future<AutoRefreshingAuthClient> _authed(Map<String, dynamic> key) async =>
      _client ??= await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson(key),
        ['https://www.googleapis.com/auth/firebase.messaging'],
      );

  @override
  Future<void> bookingPlaced(Booking b) async {
    final key = await _key;
    final client = await _authed(key);
    final res = await client.post(
      Uri.https('fcm.googleapis.com', '/v1/projects/${key['project_id']}/messages:send'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': {
          'topic': _topic,
          'notification': {
            'title': 'New booking at ${b.spaceName}',
            'body': 'Room ${b.roomNumber} · ${dateKey(b.date)} ${b.slot} · ${b.seats} seats',
          },
          'android': {
            'priority': 'HIGH',
            'notification': {'channel_id': _channelId},
          },
        },
      }),
    );
    if (res.statusCode != 200) throw http.ClientException('FCM ${res.statusCode}: ${res.body}');
  }
}
