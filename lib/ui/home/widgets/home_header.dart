import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [colors.primaryContainer, colors.tertiaryContainer],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '10 Flutter Exercises',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    'Learn Flutter from beginner to advanced in one project.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Chip(
                    avatar: const Icon(Icons.school_outlined, size: 18),
                    label: const Text('10 Exercises'),
                    backgroundColor: colors.surface.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.medium),
            Icon(Icons.flutter_dash, size: 64, color: colors.primary),
          ],
        ),
      ),
    );
  }
}
