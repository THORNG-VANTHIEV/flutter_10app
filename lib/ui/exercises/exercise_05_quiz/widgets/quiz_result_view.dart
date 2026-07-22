import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/primary_button.dart';

class QuizResultView extends StatelessWidget {
  const QuizResultView({
    required this.score,
    required this.total,
    required this.onRestart,
    super.key,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0 ? 0 : ((score / total) * 100).round();
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 88,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            'Quiz complete!',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            '$score / $total',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text('$percentage% correct'),
          const SizedBox(height: AppSpacing.large),
          PrimaryButton(
            key: const Key('quiz_restart'),
            label: 'Restart quiz',
            icon: Icons.replay,
            onPressed: onRestart,
          ),
        ],
      ),
    );
  }
}
