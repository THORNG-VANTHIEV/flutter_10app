import 'package:flutter/material.dart';

import '../../../app/routes/app_routes.dart';

class ExerciseItem {
  const ExerciseItem({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.concepts,
    required this.route,
    required this.icon,
    this.estimatedMinutes,
    this.isCompleted = false,
  });

  final int number;
  final String title;
  final String subtitle;
  final String level;
  final List<String> concepts;
  final String route;
  final IconData icon;
  final int? estimatedMinutes;
  final bool isCompleted;
}

const exerciseItems = <ExerciseItem>[
  ExerciseItem(
    number: 1,
    title: 'Counter App',
    subtitle: 'Learn mutable state with StatefulWidget and setState.',
    level: 'Beginner',
    concepts: ['StatefulWidget', 'setState'],
    route: AppRoutes.counter,
    icon: Icons.exposure_plus_1,
    estimatedMinutes: 15,
  ),
  ExerciseItem(
    number: 2,
    title: 'Profile Card',
    subtitle: 'Compose a responsive personal profile from common widgets.',
    level: 'Beginner',
    concepts: ['Column', 'Card', 'ListTile'],
    route: AppRoutes.profileCard,
    icon: Icons.person,
    estimatedMinutes: 20,
  ),
  ExerciseItem(
    number: 3,
    title: 'BMI Calculator',
    subtitle: 'Validate form input and render a calculated result.',
    level: 'Beginner',
    concepts: ['TextField', 'Validation', 'Controllers'],
    route: AppRoutes.bmi,
    icon: Icons.monitor_weight,
    estimatedMinutes: 30,
  ),
  ExerciseItem(
    number: 4,
    title: 'To-Do List',
    subtitle: 'Add, complete, and remove items from a dynamic list.',
    level: 'Intermediate',
    concepts: ['ListView', 'Dialog', 'Dismissible'],
    route: AppRoutes.todo,
    icon: Icons.checklist,
    estimatedMinutes: 35,
  ),
  ExerciseItem(
    number: 5,
    title: 'Quiz App',
    subtitle: 'Move through questions, evaluate answers, and track score.',
    level: 'Intermediate',
    concepts: ['Models', 'Indexed state', 'Conditional UI'],
    route: AppRoutes.quiz,
    icon: Icons.quiz,
    estimatedMinutes: 40,
  ),
  ExerciseItem(
    number: 6,
    title: 'Calculator',
    subtitle: 'Build decimal-safe arithmetic with a responsive button grid.',
    level: 'Intermediate',
    concepts: ['GridView', 'switch', 'String parsing'],
    route: AppRoutes.calculator,
    icon: Icons.calculate,
    estimatedMinutes: 45,
  ),
  ExerciseItem(
    number: 7,
    title: 'Stopwatch',
    subtitle: 'Manage a periodic timer and clean up its lifecycle.',
    level: 'Intermediate',
    concepts: ['Timer.periodic', 'Duration', 'dispose'],
    route: AppRoutes.stopwatch,
    icon: Icons.timer,
    estimatedMinutes: 35,
  ),
  ExerciseItem(
    number: 8,
    title: 'Notes App',
    subtitle: 'Create persistent notes with local JSON storage.',
    level: 'Advanced',
    concepts: ['shared_preferences', 'JSON', 'async/await'],
    route: AppRoutes.notes,
    icon: Icons.note_alt,
    estimatedMinutes: 55,
  ),
  ExerciseItem(
    number: 9,
    title: 'Weather App',
    subtitle: 'Load and present current weather from a REST API.',
    level: 'Advanced',
    concepts: ['HTTP', 'FutureBuilder', 'Error handling'],
    route: AppRoutes.weather,
    icon: Icons.cloud,
    estimatedMinutes: 60,
  ),
  ExerciseItem(
    number: 10,
    title: 'Expense Tracker',
    subtitle: 'Combine forms, dates, categories, totals, and list state.',
    level: 'Advanced',
    concepts: ['Bottom sheet', 'fold', 'Date handling'],
    route: AppRoutes.expenses,
    icon: Icons.account_balance_wallet,
    estimatedMinutes: 70,
  ),
];
