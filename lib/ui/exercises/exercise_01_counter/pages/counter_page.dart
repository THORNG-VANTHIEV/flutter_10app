import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../widgets/counter_controls.dart';

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int _count = 0;

  void _increment() => setState(() => _count++);

  void _decrement() {
    if (_count == 0) {
      return;
    }
    setState(() => _count--);
  }

  void _addFive() => setState(() => _count += 5);

  void _reset() => setState(() => _count = 0);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExercisePageScaffold(
      title: 'Counter App',
      actions: [
        IconButton(
          tooltip: 'Reset counter',
          onPressed: _reset,
          icon: const Icon(Icons.refresh),
        ),
      ],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            key: const Key('counter_decrement'),
            heroTag: 'counter_decrement_button',
            onPressed: _decrement,
            tooltip: 'Decrease counter',
            child: const Icon(Icons.remove),
          ),
          const SizedBox(width: AppSpacing.medium),
          FloatingActionButton.extended(
            key: const Key('counter_increment'),
            heroTag: 'counter_increment_button',
            onPressed: _increment,
            tooltip: 'Increase counter',
            icon: const Icon(Icons.add),
            label: const Text('Increment'),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Current count',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.medium),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Text(
                '$_count',
                key: ValueKey(_count),
                style: AppTextStyles.heroNumber.copyWith(
                  color: _count > 10 ? colors.error : colors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            CounterControls(onAddFive: _addFive, onReset: _reset),
            const SizedBox(height: 96),
          ],
        ),
      ),
    );
  }
}
