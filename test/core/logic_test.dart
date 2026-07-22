import 'dart:convert';
import 'dart:io';

import 'package:flutter_10_exercises/core/utils/number_formatter.dart';
import 'package:flutter_10_exercises/core/utils/time_formatter.dart';
import 'package:flutter_10_exercises/services/device_location_service.dart';
import 'package:flutter_10_exercises/services/weather_api_service.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_03_bmi_calculator/models/bmi_result.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_05_quiz/data/question_data.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_05_quiz/models/quiz_logic.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_06_calculator/models/calculator_engine.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_08_notes/models/note.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_09_weather/models/weather_data.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_10_expense_tracker/models/expense.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('BMI calculation', () {
    test('calculates and classifies a normal BMI', () {
      final result = BmiResult.calculate(
        heightCentimeters: 170,
        weightKilograms: 65,
      );

      expect(result.value, closeTo(22.49, 0.01));
      expect(result.classification, 'Normal');
    });

    test('covers all classification boundaries', () {
      expect(BmiResult.classify(18.4), 'Underweight');
      expect(BmiResult.classify(18.5), 'Normal');
      expect(BmiResult.classify(25), 'Overweight');
      expect(BmiResult.classify(30), 'Obese');
    });
  });

  group('Calculator arithmetic', () {
    test('evaluates common operators', () {
      expect(CalculatorEngine.evaluate(12, 34, '+'), 46);
      expect(CalculatorEngine.evaluate(10, 2, '÷'), 5);
      expect(CalculatorEngine.evaluate(5, 3, '-'), 2);
      expect(CalculatorEngine.evaluate(4, 2.5, '×'), 10);
    });

    test('reports division by zero', () {
      expect(
        () => CalculatorEngine.evaluate(10, 0, '÷'),
        throwsA(isA<CalculatorException>()),
      );
    });
  });

  test('formats stopwatch time to tenths', () {
    const elapsed = Duration(minutes: 2, seconds: 3, milliseconds: 400);
    expect(TimeFormatter.stopwatch(elapsed), '02:03.4');
  });

  test('quiz scoring counts only correct answers', () {
    final score = QuizLogic.scoreAnswers(quizQuestions, const [0, 0, 1, 2, 1]);
    expect(score, 4);
  });

  test('expense total uses every amount', () {
    final expenses = [
      Expense(
        id: '1',
        title: 'Lunch',
        amount: 10.5,
        date: DateTime(2026, 7, 22),
        category: ExpenseCategory.food,
      ),
      Expense(
        id: '2',
        title: 'Bus',
        amount: 2,
        date: DateTime(2026, 7, 22),
        category: ExpenseCategory.transport,
      ),
    ];

    expect(calculateExpenseTotal(expenses), 12.5);
    expect(NumberFormatter.currency(12.5), r'$12.50');
  });

  test('note JSON serialization round-trips safely', () {
    final note = Note(
      id: 'note-1',
      content: 'Study StatefulWidget',
      createdAt: DateTime.utc(2026, 7, 22, 8),
      updatedAt: DateTime.utc(2026, 7, 22, 9),
    );

    final decoded = Note.decodeList(Note.encodeList([note]));

    expect(decoded, hasLength(1));
    expect(decoded.single.id, note.id);
    expect(decoded.single.content, note.content);
    expect(decoded.single.createdAt, note.createdAt);
    expect(decoded.single.updatedAt, note.updatedAt);
    expect(Note.decodeList('invalid JSON'), isEmpty);
  });

  test('weather response parses from a local fixture', () {
    final source = File(
      'test/fixtures/weather_response.json',
    ).readAsStringSync();
    final json = jsonDecode(source) as Map<String, dynamic>;

    final weather = WeatherData.fromOpenMeteo(json, locationName: 'Phnom Penh');

    expect(weather.temperature, 31.4);
    expect(weather.windSpeed, 8.7);
    expect(weather.weatherCode, 2);
    expect(weather.description, 'Partly cloudy');
    expect(weather.observedAt, DateTime(2026, 7, 22, 10, 15));
  });

  test('weather selects the visual scene from conditions and temperature', () {
    WeatherData weather({required double temperature, required int code}) {
      return WeatherData(
        temperature: temperature,
        windSpeed: 8,
        weatherCode: code,
        locationName: 'Test location',
      );
    }

    expect(
      weather(temperature: 34, code: 0).visualCondition,
      WeatherVisualCondition.hot,
    );
    expect(
      weather(temperature: 23, code: 0).visualCondition,
      WeatherVisualCondition.clear,
    );
    expect(
      weather(temperature: 23, code: 2).visualCondition,
      WeatherVisualCondition.cloudy,
    );
    expect(
      weather(temperature: 23, code: 45).visualCondition,
      WeatherVisualCondition.foggy,
    );
    expect(
      weather(temperature: 23, code: 61).visualCondition,
      WeatherVisualCondition.rain,
    );
    expect(
      weather(temperature: -2, code: 71).visualCondition,
      WeatherVisualCondition.winter,
    );
    expect(
      weather(temperature: 18, code: 95).visualCondition,
      WeatherVisualCondition.thunderstorm,
    );
    expect(weather(temperature: -2, code: 85).description, 'Snow showers');
  });

  test('weather service resolves location search results', () async {
    late Uri requestedUri;
    final service = WeatherApiService(
      client: MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'results': [
              {
                'name': 'Phnom Penh',
                'latitude': 11.56245,
                'longitude': 104.91601,
                'admin1': 'Phnom Penh',
                'country': 'Cambodia',
                'country_code': 'KH',
              },
            ],
          }),
          200,
        );
      }),
    );

    final locations = await service.searchLocations('Phnom Penh');

    expect(requestedUri.host, 'geocoding-api.open-meteo.com');
    expect(requestedUri.path, '/v1/search');
    expect(requestedUri.queryParameters['name'], 'Phnom Penh');
    expect(requestedUri.queryParameters['count'], '5');
    expect(locations, hasLength(1));
    expect(locations.single.name, 'Phnom Penh');
    expect(locations.single.latitude, 11.56245);
    expect(locations.single.longitude, 104.91601);
    expect(locations.single.subtitle, 'Cambodia');
    expect(locations.single.weatherLabel, 'Phnom Penh, Cambodia');
  });

  test('device coordinates resolve to a specific locality name', () async {
    final service = DeviceLocationService(
      reverseGeocoder: (latitude, longitude) async => const [
        Placemark(locality: 'Siem Reap', country: 'Cambodia'),
      ],
    );

    final name = await service.resolveLocationName(
      const DeviceCoordinates(latitude: 13.3633, longitude: 103.8564),
    );

    expect(name, 'Siem Reap, Cambodia');
  });
}
