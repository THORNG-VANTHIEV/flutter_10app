import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';
import '../ui/exercises/exercise_09_weather/models/weather_data.dart';
import '../ui/exercises/exercise_09_weather/models/weather_location.dart';

class WeatherApiService {
  WeatherApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<WeatherLocation>> searchLocations(
    String query, {
    int count = 5,
  }) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.length < 2) {
      return const [];
    }

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': normalizedQuery,
      'count': count.clamp(1, 10).toString(),
      'language': 'en',
      'format': 'json',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(AppConstants.weatherTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw WeatherApiException(
          'Location service returned status ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherApiException('Unexpected location response.');
      }
      final results = decoded['results'];
      if (results == null) {
        return const [];
      }
      if (results is! List<dynamic>) {
        throw const WeatherApiException('Unexpected location results.');
      }

      final locations = <WeatherLocation>[];
      for (final result in results) {
        if (result is! Map<String, dynamic>) {
          continue;
        }
        try {
          locations.add(WeatherLocation.fromOpenMeteo(result));
        } on FormatException {
          continue;
        }
      }
      return locations;
    } on WeatherApiException {
      rethrow;
    } on FormatException {
      throw const WeatherApiException('The location response was invalid.');
    } on Exception {
      throw const WeatherApiException(
        'Could not search locations. Check your internet connection.',
      );
    }
  }

  Future<WeatherData> fetchCurrentWeather({
    required double latitude,
    required double longitude,
    String locationName = 'Current location',
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current': 'temperature_2m,wind_speed_10m,weather_code',
      'timezone': 'auto',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(AppConstants.weatherTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw WeatherApiException(
          'Weather service returned status ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherApiException('Unexpected weather response.');
      }
      return WeatherData.fromOpenMeteo(decoded, locationName: locationName);
    } on WeatherApiException {
      rethrow;
    } on FormatException {
      throw const WeatherApiException('The weather response was invalid.');
    } on Exception {
      throw const WeatherApiException(
        'Could not load weather. Check your internet connection.',
      );
    }
  }
}

class WeatherApiException implements Exception {
  const WeatherApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
