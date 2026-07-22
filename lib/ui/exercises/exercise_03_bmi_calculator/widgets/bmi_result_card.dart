import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../models/bmi_result.dart';

class BmiResultCard extends StatelessWidget {
  const BmiResultCard({required this.result, super.key});

  final BmiResult result;

  Color _classificationColor() {
    return switch (result.classification) {
      'Normal' => AppColors.success,
      'Underweight' => AppColors.info,
      'Overweight' => AppColors.warning,
      _ => AppColors.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _classificationColor();
    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Row(
          children: [
            Icon(Icons.health_and_safety_outlined, size: 44, color: color),
            const SizedBox(width: AppSpacing.medium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your BMI',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Text(
                    result.value.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    result.classification,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
