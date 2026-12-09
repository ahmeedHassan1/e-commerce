import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/app_exception.dart';
import '../domain/space_repository.dart';

class GeolocatorLocationProvider implements LocationProvider {
  @override
  Future<Coordinates> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppException('Turn on location services and try again.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const AppException('Location permission is required to register a space.');
    }
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return Coordinates(p.latitude, p.longitude, address: await _addressOf(p.latitude, p.longitude));
  }

  /// The address is a nicety on top of the coordinates, so a failed lookup (offline, no geocoder) yields ''.
  Future<String> _addressOf(double lat, double lng) async {
    try {
      final p = (await Geocoding().placemarkFromCoordinates(lat, lng)).first;
      return {p.subLocality, p.locality, p.country}.whereType<String>().where((s) => s.isNotEmpty).join(', ');
    } catch (_) {
      return '';
    }
  }
}
