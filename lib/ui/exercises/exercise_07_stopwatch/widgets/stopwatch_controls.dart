import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

class StopwatchControls extends StatelessWidget {
  const StopwatchControls({
    required this.isRunning,
    required this.canReset,
    required this.onStart,
    required this.onPause,
    required this.onReset,
    super.key,
  });

  final bool isRunning;
  final bool canReset;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.medium,
      runSpacing: AppSpacing.small,
      children: [
        FilledButton.icon(
          key: const Key('stopwatch_start'),
          onPressed: isRunning ? null : onStart,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start'),
        ),
        FilledButton.tonalIcon(
          key: const Key('stopwatch_pause'),
          onPressed: isRunning ? onPause : null,
          icon: const Icon(Icons.pause),
          label: const Text('Pause'),
        ),
        OutlinedButton.icon(
          key: const Key('stopwatch_reset'),
          onPressed: canReset ? onReset : null,
          icon: const Icon(Icons.refresh),
          label: const Text('Reset'),
        ),
      ],
    );
  }
}
