import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

class CounterControls extends StatelessWidget {
  const CounterControls({
    required this.onAddFive,
    required this.onReset,
    super.key,
  });

  final VoidCallback onAddFive;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.medium,
      runSpacing: AppSpacing.small,
      children: [
        OutlinedButton.icon(
          key: const Key('counter_reset'),
          onPressed: onReset,
          icon: const Icon(Icons.refresh),
          label: const Text('Reset'),
        ),
        FilledButton.tonalIcon(
          key: const Key('counter_add_five'),
          onPressed: onAddFive,
          icon: const Icon(Icons.add),
          label: const Text('Add 5'),
        ),
      ],
    );
  }
}
