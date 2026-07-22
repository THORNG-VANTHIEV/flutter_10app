import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../models/exercise_item.dart';
import '../widgets/exercise_grid.dart';
import '../widgets/home_header.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter 10 Exercises')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: context.responsivePagePadding,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(),
              SizedBox(height: AppSpacing.large),
              Text(
                'Choose an exercise',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: AppSpacing.small),
              Text('Work from 01 to 10 for a progressive learning path.'),
              SizedBox(height: AppSpacing.medium),
              ExerciseGrid(exercises: exerciseItems),
            ],
          ),
        ),
      ),
    );
  }
}
