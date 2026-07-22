import 'package:flutter/material.dart';

import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_loading_indicator.dart';

class WeatherStatusView extends StatelessWidget {
  const WeatherStatusView.loading({super.key})
    : errorMessage = null,
      onRetry = null;

  const WeatherStatusView.error({
    required String message,
    required this.onRetry,
    super.key,
  }) : errorMessage = message;

  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (errorMessage == null) {
      return const AppLoadingIndicator(label: 'Loading weather…');
    }
    return AppErrorState(
      title: 'Weather unavailable',
      message: errorMessage!,
      onRetry: onRetry,
    );
  }
}
