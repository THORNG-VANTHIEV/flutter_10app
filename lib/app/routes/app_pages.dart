import 'package:get/get.dart';

import '../../ui/exercises/exercise_01_counter/pages/counter_page.dart';
import '../../ui/exercises/exercise_02_profile_card/pages/profile_card_page.dart';
import '../../ui/exercises/exercise_03_bmi_calculator/pages/bmi_calculator_page.dart';
import '../../ui/exercises/exercise_04_todo/pages/todo_page.dart';
import '../../ui/exercises/exercise_05_quiz/pages/quiz_page.dart';
import '../../ui/exercises/exercise_06_calculator/pages/calculator_page.dart';
import '../../ui/exercises/exercise_07_stopwatch/pages/stopwatch_page.dart';
import '../../ui/exercises/exercise_08_notes/pages/notes_page.dart';
import '../../ui/exercises/exercise_09_weather/pages/weather_page.dart';
import '../../ui/exercises/exercise_10_expense_tracker/pages/expense_tracker_page.dart';
import '../../ui/home/pages/home_page.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.home, page: () => const HomePage()),
    GetPage(name: AppRoutes.counter, page: () => const CounterPage()),
    GetPage(name: AppRoutes.profileCard, page: () => const ProfileCardPage()),
    GetPage(name: AppRoutes.bmi, page: () => const BmiCalculatorPage()),
    GetPage(name: AppRoutes.todo, page: () => const TodoPage()),
    GetPage(name: AppRoutes.quiz, page: () => const QuizPage()),
    GetPage(name: AppRoutes.calculator, page: () => const CalculatorPage()),
    GetPage(name: AppRoutes.stopwatch, page: () => const StopwatchPage()),
    GetPage(name: AppRoutes.notes, page: () => const NotesPage()),
    GetPage(name: AppRoutes.weather, page: () => const WeatherPage()),
    GetPage(name: AppRoutes.expenses, page: () => const ExpenseTrackerPage()),
  ];
}
