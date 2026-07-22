enum WeatherVisualCondition {
  clear,
  hot,
  cloudy,
  foggy,
  rain,
  winter,
  thunderstorm,
}

class WeatherData {
  const WeatherData({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.locationName,
    this.observedAt,
  });

  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final DateTime? observedAt;
  final String locationName;

  WeatherData copyWith({String? locationName}) {
    return WeatherData(
      temperature: temperature,
      windSpeed: windSpeed,
      weatherCode: weatherCode,
      observedAt: observedAt,
      locationName: locationName ?? this.locationName,
    );
  }

  factory WeatherData.fromOpenMeteo(
    Map<String, dynamic> json, {
    required String locationName,
  }) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Missing current weather data.');
    }

    final temperature = current['temperature_2m'];
    final windSpeed = current['wind_speed_10m'];
    final weatherCode = current['weather_code'];
    if (temperature is! num || windSpeed is! num || weatherCode is! num) {
      throw const FormatException('Invalid current weather values.');
    }

    return WeatherData(
      temperature: temperature.toDouble(),
      windSpeed: windSpeed.toDouble(),
      weatherCode: weatherCode.toInt(),
      observedAt: DateTime.tryParse(current['time']?.toString() ?? ''),
      locationName: locationName,
    );
  }

  WeatherVisualCondition get visualCondition {
    if (weatherCode >= 95) {
      return WeatherVisualCondition.thunderstorm;
    }
    if ((weatherCode >= 71 && weatherCode <= 77) ||
        (weatherCode >= 85 && weatherCode <= 86)) {
      return WeatherVisualCondition.winter;
    }
    if ((weatherCode >= 51 && weatherCode <= 67) ||
        (weatherCode >= 80 && weatherCode <= 82)) {
      return WeatherVisualCondition.rain;
    }
    if (weatherCode == 45 || weatherCode == 48) {
      return WeatherVisualCondition.foggy;
    }
    if (temperature >= 30) {
      return WeatherVisualCondition.hot;
    }
    if (temperature <= 5) {
      return WeatherVisualCondition.winter;
    }
    if (weatherCode >= 1 && weatherCode <= 3) {
      return WeatherVisualCondition.cloudy;
    }
    return WeatherVisualCondition.clear;
  }

  String get description {
    if (weatherCode == 0) {
      return 'Clear sky';
    }
    if (weatherCode == 1) {
      return 'Mainly clear';
    }
    if (weatherCode == 2) {
      return 'Partly cloudy';
    }
    if (weatherCode == 3) {
      return 'Overcast';
    }
    if (weatherCode == 45 || weatherCode == 48) {
      return 'Foggy';
    }
    if (weatherCode >= 51 && weatherCode <= 57) {
      return 'Drizzle';
    }
    if (weatherCode >= 61 && weatherCode <= 67) {
      return 'Rainy';
    }
    if (weatherCode >= 71 && weatherCode <= 77) {
      return 'Snowy';
    }
    if (weatherCode >= 80 && weatherCode <= 82) {
      return 'Rain showers';
    }
    if (weatherCode >= 85 && weatherCode <= 86) {
      return 'Snow showers';
    }
    if (weatherCode >= 95) {
      return 'Thunderstorm';
    }
    return 'Cloudy';
  }
}
