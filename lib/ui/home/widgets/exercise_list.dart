import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../models/exercise_item.dart';
import 'exercise_card.dart';

class ExerciseList extends StatelessWidget {
  const ExerciseList({required this.exercises, super.key});

  final List<ExerciseItem> exercises;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final exercise in exercises) ...[
          ExerciseCard(
            key: ValueKey('exercise_card_${exercise.number}'),
            exercise: exercise,
          ),
          if (exercise != exercises.last)
            const SizedBox(height: AppSpacing.medium),
        ],
      ],
    );
  }
}
