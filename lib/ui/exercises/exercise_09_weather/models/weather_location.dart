class WeatherLocation {
  const WeatherLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country,
    this.admin1,
    this.countryCode,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String? country;
  final String? admin1;
  final String? countryCode;

  factory WeatherLocation.fromOpenMeteo(Map<String, dynamic> json) {
    final name = json['name'];
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    if (name is! String || latitude is! num || longitude is! num) {
      throw const FormatException('Invalid location data.');
    }

    return WeatherLocation(
      name: name,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      country: _optionalString(json['country']),
      admin1: _optionalString(json['admin1']),
      countryCode: _optionalString(json['country_code']),
    );
  }

  String get subtitle {
    final parts = <String>[];
    final region = admin1;
    if (region != null && region.toLowerCase() != name.toLowerCase()) {
      parts.add(region);
    }
    if (country case final country?
        when country.toLowerCase() != name.toLowerCase()) {
      parts.add(country);
    }
    return parts.isEmpty ? countryCode ?? 'Location' : parts.join(', ');
  }

  String get weatherLabel {
    final countryName = country;
    if (countryName == null ||
        countryName.toLowerCase() == name.toLowerCase()) {
      return name;
    }
    return '$name, $countryName';
  }

  static String? _optionalString(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    return value.trim();
  }
}
