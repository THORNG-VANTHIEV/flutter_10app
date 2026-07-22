import 'package:flutter/material.dart';

class CalculatorButton extends StatelessWidget {
  const CalculatorButton({
    required this.label,
    required this.onPressed,
    this.isOperator = false,
    this.isDestructive = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isOperator;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isDestructive
        ? colors.errorContainer
        : isOperator
        ? colors.primaryContainer
        : colors.surfaceContainerHigh;
    final foreground = isDestructive
        ? colors.onErrorContainer
        : isOperator
        ? colors.onPrimaryContainer
        : colors.onSurface;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
