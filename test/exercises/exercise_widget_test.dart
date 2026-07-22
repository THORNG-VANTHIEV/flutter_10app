import 'package:flutter/material.dart';
import 'package:flutter_10_exercises/services/device_location_service.dart';
import 'package:flutter_10_exercises/services/local_storage_service.dart';
import 'package:flutter_10_exercises/services/weather_api_service.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_01_counter/pages/counter_page.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_02_profile_card/pages/profile_card_page.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_03_bmi_calculator/pages/bmi_calculator_page.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_04_todo/pages/todo_page.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_05_quiz/data/question_data.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_05_quiz/pages/quiz_page.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_05_quiz/widgets/answer_button.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_06_calculator/pages/calculator_page.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_08_notes/pages/notes_page.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_09_weather/models/weather_data.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_09_weather/models/weather_location.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_09_weather/pages/weather_page.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_09_weather/widgets/weather_content.dart';
import 'package:flutter_10_exercises/ui/exercises/exercise_10_expense_tracker/pages/expense_tracker_page.dart';
import 'package:flutter_10_exercises/ui/home/models/exercise_item.dart';
import 'package:flutter_10_exercises/ui/home/pages/home_page.dart';
import 'package:flutter_10_exercises/ui/home/widgets/exercise_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Widget _testApp(Widget child) {
  return MaterialApp(
    theme: ThemeData(useMaterial3: true),
    builder: (context, appChild) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: appChild!,
      );
    },
    home: child,
  );
}

void _usePhoneSize(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(430, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _FakeDeviceLocationService extends DeviceLocationService {
  _FakeDeviceLocationService(this.locations, {this.locationNames = const []});

  final List<DeviceCoordinates> locations;
  final List<String?> locationNames;
  var requestCount = 0;
  var nameRequestCount = 0;

  @override
  Future<DeviceCoordinates> getCurrentLocation() async {
    return locations[requestCount++];
  }

  @override
  Future<String?> resolveLocationName(DeviceCoordinates coordinates) async {
    if (nameRequestCount >= locationNames.length) {
      return null;
    }
    return locationNames[nameRequestCount++];
  }
}

class _RecordingWeatherApiService extends WeatherApiService {
  _RecordingWeatherApiService({this.locationResults = const []})
    : super(client: MockClient((_) async => http.Response('{}', 200)));

  final List<WeatherLocation> locationResults;
  final requestedLocations = <DeviceCoordinates>[];
  final searchQueries = <String>[];

  @override
  Future<List<WeatherLocation>> searchLocations(
    String query, {
    int count = 5,
  }) async {
    searchQueries.add(query);
    return locationResults;
  }

  @override
  Future<WeatherData> fetchCurrentWeather({
    required double latitude,
    required double longitude,
    String locationName = 'Current location',
  }) async {
    requestedLocations.add(
      DeviceCoordinates(latitude: latitude, longitude: longitude),
    );
    return WeatherData(
      temperature: 30,
      windSpeed: 8,
      weatherCode: 1,
      locationName: locationName,
    );
  }
}

class _MemoryLocalStorageService extends LocalStorageService {
  String? storedValue;

  @override
  Future<String?> readString(String key) async => storedValue;

  @override
  Future<bool> writeString(String key, String value) async {
    storedValue = value;
    return true;
  }
}

void main() {
  testWidgets('dashboard builds exactly ten ordered exercise cards', (
    tester,
  ) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const HomePage()));

    expect(find.byType(ExerciseCard), findsNWidgets(10));
    expect(
      exerciseItems.map((item) => item.number),
      orderedEquals(List<int>.generate(10, (index) => index + 1)),
    );
    expect(exerciseItems.map((item) => item.route).toSet(), hasLength(10));
    for (final exercise in exerciseItems) {
      expect(find.text(exercise.title), findsOneWidget);
    }
  });

  testWidgets('counter increments and resets', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const CounterPage()));

    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.byKey(const Key('counter_increment')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('counter_reset')));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('profile card shows professional contact and social sections', (
    tester,
  ) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const ProfileCardPage()));

    expect(find.text('Thorng Vanthiev'), findsOneWidget);
    expect(find.text('Flutter Student Developer'), findsOneWidget);
    expect(find.text('Contact details'), findsOneWidget);
    expect(find.byKey(const Key('profile_phone')), findsOneWidget);
    expect(find.byKey(const Key('profile_email')), findsOneWidget);
    expect(find.byKey(const Key('profile_address')), findsOneWidget);

    await tester.ensureVisible(find.text('Find me online'));
    await tester.pumpAndSettle();

    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('TikTok'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('BMI form displays validation errors', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const BmiCalculatorPage()));

    await tester.enterText(find.byKey(const Key('bmi_height')), 'abc');
    await tester.tap(find.byKey(const Key('bmi_calculate')));
    await tester.pump();

    expect(find.text('Enter a valid number.'), findsOneWidget);
    expect(find.text('Weight is required.'), findsOneWidget);
  });

  testWidgets('to-do empty state changes after adding a task', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const TodoPage()));
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('Plan your next win'), findsOneWidget);
    expect(find.byKey(const Key('todo_empty_add_button')), findsNothing);

    await tester.tap(find.byKey(const Key('todo_add_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('todo_title_input')),
      'Read Flutter docs',
    );
    await tester.tap(find.byKey(const Key('todo_add_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('No tasks yet'), findsNothing);
    expect(find.text('Read Flutter docs'), findsOneWidget);
    expect(find.text('0 of 1 completed'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(find.text('Everything is done!'), findsOneWidget);
    expect(find.text('1 of 1 completed'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('todo_filter_active')));
    await tester.pumpAndSettle();
    expect(find.text('No active tasks'), findsOneWidget);

    await tester.tap(find.byKey(const Key('todo_filter_completed')));
    await tester.pumpAndSettle();
    expect(find.text('Read Flutter docs'), findsOneWidget);
  });

  testWidgets('to-do delete message disappears after two seconds', (
    tester,
  ) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const TodoPage()));

    await tester.tap(find.byKey(const Key('todo_add_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('todo_title_input')),
      'Temporary task',
    );
    await tester.tap(find.byKey(const Key('todo_add_confirm')));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Temporary task'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Deleted “Temporary task”'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('Deleted “Temporary task”'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Deleted “Temporary task”'), findsNothing);
  });

  testWidgets('quiz result appears after the final answer', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const QuizPage()));

    for (var index = 0; index < quizQuestions.length; index++) {
      await tester.tap(find.byType(AnswerButton).first);
      await tester.pump();
    }

    expect(find.text('Quiz complete!'), findsOneWidget);
    expect(find.byKey(const Key('quiz_restart')), findsOneWidget);
  });

  testWidgets('calculator keypad sits flush with the bottom of its viewport', (
    tester,
  ) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const CalculatorPage()));

    final keypadBottom = tester.getBottomRight(find.byType(GridView)).dy;
    final lastButtonBottom = tester
        .getBottomRight(find.byKey(const Key('calculator_button_%')))
        .dy;

    expect(keypadBottom - lastButtonBottom, lessThan(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('notes workspace creates, persists, and searches notes', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final storage = _MemoryLocalStorageService();
    await tester.pumpWidget(_testApp(NotesPage(storageService: storage)));
    await tester.pumpAndSettle();

    expect(find.text('Ideas worth keeping'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('notes_add_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('note_content_input')),
      'Design the modern notes screen',
    );
    await tester.tap(find.byKey(const Key('note_save')));
    await tester.pumpAndSettle();

    expect(find.text('Design the modern notes screen'), findsOneWidget);
    expect(find.text('1 NOTE'), findsOneWidget);
    expect(storage.storedValue, contains('Design the modern notes screen'));

    await tester.enterText(
      find.byKey(const Key('notes_search_input')),
      'missing',
    );
    await tester.pump();
    expect(find.text('No matching notes'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('notes_search_input')),
      'modern',
    );
    await tester.pump();
    expect(find.text('Design the modern notes screen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('weather loads and refreshes using current device coordinates', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final locationService = _FakeDeviceLocationService(
      const [
        DeviceCoordinates(latitude: 11.55, longitude: 104.91),
        DeviceCoordinates(latitude: 13.36, longitude: 103.86),
      ],
      locationNames: const ['Phnom Penh, Cambodia', 'Siem Reap, Cambodia'],
    );
    final weatherService = _RecordingWeatherApiService();

    await tester.pumpWidget(
      _testApp(
        WeatherPage(
          locationService: locationService,
          weatherService: weatherService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Phnom Penh, Cambodia'), findsOneWidget);
    expect(find.byKey(const Key('weather_scene_hot')), findsOneWidget);
    expect(locationService.requestCount, 1);
    expect(locationService.nameRequestCount, 1);
    expect(weatherService.requestedLocations.single.latitude, 11.55);
    expect(weatherService.requestedLocations.single.longitude, 104.91);

    await tester.tap(find.byTooltip('Refresh weather'));
    await tester.pumpAndSettle();

    expect(locationService.requestCount, 2);
    expect(locationService.nameRequestCount, 2);
    expect(find.text('Siem Reap, Cambodia'), findsOneWidget);
    expect(weatherService.requestedLocations.last.latitude, 13.36);
    expect(weatherService.requestedLocations.last.longitude, 103.86);
  });

  testWidgets('weather UI switches between rain, hot, and winter scenes', (
    tester,
  ) async {
    _usePhoneSize(tester);

    Future<void> showWeather({
      required double temperature,
      required int weatherCode,
    }) async {
      await tester.pumpWidget(
        _testApp(
          WeatherContent(
            weather: WeatherData(
              temperature: temperature,
              windSpeed: 12,
              weatherCode: weatherCode,
              locationName: 'Scene preview',
            ),
            onRefresh: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await showWeather(temperature: 24, weatherCode: 61);
    expect(find.byKey(const Key('weather_scene_rain')), findsOneWidget);

    await showWeather(temperature: 35, weatherCode: 0);
    expect(find.byKey(const Key('weather_scene_hot')), findsOneWidget);

    await showWeather(temperature: -3, weatherCode: 71);
    expect(find.byKey(const Key('weather_scene_winter')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('weather searches and refreshes a selected location', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final locationService = _FakeDeviceLocationService(const [
      DeviceCoordinates(latitude: 11.55, longitude: 104.91),
    ]);
    final weatherService = _RecordingWeatherApiService(
      locationResults: const [
        WeatherLocation(
          name: 'Paris',
          latitude: 48.8566,
          longitude: 2.3522,
          admin1: 'Île-de-France',
          country: 'France',
          countryCode: 'FR',
        ),
      ],
    );

    await tester.pumpWidget(
      _testApp(
        WeatherPage(
          locationService: locationService,
          weatherService: weatherService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('weather_search_input')), 'S');
    await tester.pumpAndSettle();
    expect(find.text('Siem Reap'), findsOneWidget);
    expect(find.text('Singapore'), findsOneWidget);
    expect(weatherService.searchQueries, isEmpty);

    await tester.enterText(
      find.byKey(const Key('weather_search_input')),
      'Paris',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(weatherService.searchQueries, ['Paris']);
    expect(find.byKey(const Key('weather_location_result_0')), findsOneWidget);

    await tester.tap(find.byKey(const Key('weather_location_result_0')));
    await tester.pumpAndSettle();

    expect(find.text('Paris, France'), findsOneWidget);
    expect(weatherService.requestedLocations.last.latitude, 48.8566);
    expect(weatherService.requestedLocations.last.longitude, 2.3522);
    expect(locationService.requestCount, 1);

    await tester.tap(find.byTooltip('Refresh weather'));
    await tester.pumpAndSettle();

    expect(weatherService.requestedLocations.last.latitude, 48.8566);
    expect(weatherService.requestedLocations.last.longitude, 2.3522);
    expect(locationService.requestCount, 1);
  });

  testWidgets('expense total updates after adding an expense', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_testApp(const ExpenseTrackerPage()));

    await tester.tap(find.byKey(const Key('expense_add_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('expense_title_input')),
      'Lunch',
    );
    await tester.enterText(
      find.byKey(const Key('expense_amount_input')),
      '12.50',
    );
    await tester.ensureVisible(find.byKey(const Key('expense_save')));
    await tester.tap(find.byKey(const Key('expense_save')));
    await tester.pumpAndSettle();

    final total = tester.widget<Text>(find.byKey(const Key('expense_total')));
    expect(total.data, r'$12.50');
    expect(find.text('Lunch'), findsOneWidget);
  });
}
