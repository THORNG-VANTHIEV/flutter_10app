import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../widgets/stopwatch_controls.dart';

class StopwatchPage extends StatefulWidget {
  const StopwatchPage({super.key});

  @override
  State<StopwatchPage> createState() => _StopwatchPageState();
}

class _StopwatchPageState extends State<StopwatchPage> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  bool get _isRunning => _stopwatch.isRunning;

  void _start() {
    if (_stopwatch.isRunning) {
      return;
    }
    _stopwatch.start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _elapsed = _stopwatch.elapsed);
    });
    setState(() {});
  }

  void _pause() {
    _stopwatch.stop();
    _ticker?.cancel();
    _ticker = null;
    setState(() => _elapsed = _stopwatch.elapsed);
  }

  void _reset() {
    _ticker?.cancel();
    _ticker = null;
    _stopwatch
      ..stop()
      ..reset();
    setState(() => _elapsed = Duration.zero);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExercisePageScaffold(
      title: 'Stopwatch',
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.large,
                vertical: AppSpacing.xLarge,
              ),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  TimeFormatter.stopwatch(_elapsed),
                  key: const Key('stopwatch_display'),
                  style: AppTextStyles.timer.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xLarge),
            StopwatchControls(
              isRunning: _isRunning,
              canReset: _elapsed > Duration.zero || _isRunning,
              onStart: _start,
              onPause: _pause,
              onReset: _reset,
            ),
          ],
        ),
      ),
    );
  }
}
