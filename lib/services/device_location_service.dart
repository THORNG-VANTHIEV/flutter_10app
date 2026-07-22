import 'dart:async';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

typedef ReverseGeocoder =
    Future<List<Placemark>> Function(double latitude, double longitude);

class DeviceLocationService {
  DeviceLocationService({this.reverseGeocoder});

  final ReverseGeocoder? reverseGeocoder;

  Future<DeviceCoordinates> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw const DeviceLocationException(
          'Location services are disabled. Turn on device location and try again.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw const DeviceLocationException(
          'Location permission was denied. Allow location access to load local weather.',
        );
      }
      if (permission == LocationPermission.deniedForever) {
        throw const DeviceLocationException(
          'Location permission is permanently denied. Enable it in device settings and try again.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return DeviceCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on DeviceLocationException {
      rethrow;
    } on TimeoutException {
      throw const DeviceLocationException(
        'Getting the current location took too long. Please try again.',
      );
    } on Exception {
      throw const DeviceLocationException(
        'Could not get the current device location. Please try again.',
      );
    }
  }

  Future<String?> resolveLocationName(DeviceCoordinates coordinates) async {
    try {
      final resolver =
          reverseGeocoder ??
          (latitude, longitude) =>
              Geocoding().placemarkFromCoordinates(latitude, longitude);
      final placemarks = await resolver(
        coordinates.latitude,
        coordinates.longitude,
      ).timeout(const Duration(seconds: 5));
      if (placemarks.isEmpty) {
        return null;
      }
      return _formatLocationName(placemarks.first);
    } on Exception {
      return null;
    }
  }

  String? _formatLocationName(Placemark placemark) {
    String? firstAvailable(Iterable<String?> values) {
      for (final value in values) {
        final normalized = value?.trim();
        if (normalized != null && normalized.isNotEmpty) {
          return normalized;
        }
      }
      return null;
    }

    final locality = firstAvailable([
      placemark.locality,
      placemark.subLocality,
      placemark.subAdministrativeArea,
      placemark.administrativeArea,
      placemark.name,
    ]);
    final country = firstAvailable([
      placemark.country,
      placemark.isoCountryCode,
    ]);
    if (locality == null) {
      return country;
    }
    if (country == null || locality.toLowerCase() == country.toLowerCase()) {
      return locality;
    }
    return '$locality, $country';
  }
}

class DeviceCoordinates {
  const DeviceCoordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class DeviceLocationException implements Exception {
  const DeviceLocationException(this.message);

  final String message;

  @override
  String toString() => message;
}
