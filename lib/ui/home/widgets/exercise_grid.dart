import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../models/exercise_item.dart';
import 'exercise_card.dart';
import 'exercise_list.dart';

class ExerciseGrid extends StatelessWidget {
  const ExerciseGrid({required this.exercises, super.key});

  final List<ExerciseItem> exercises;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return ExerciseList(exercises: exercises);
        }

        final columns = constraints.maxWidth >= 900 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: exercises.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.medium,
            mainAxisSpacing: AppSpacing.medium,
            mainAxisExtent: columns == 3 ? 400 : 370,
          ),
          itemBuilder: (context, index) {
            final exercise = exercises[index];
            return ExerciseCard(
              key: ValueKey('exercise_card_${exercise.number}'),
              exercise: exercise,
            );
          },
        );
      },
    );
  }
}
