import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/time_formatter.dart';
import '../models/weather_data.dart';

class WeatherContent extends StatefulWidget {
  const WeatherContent({
    required this.weather,
    required this.onRefresh,
    super.key,
  });

  final WeatherData weather;
  final RefreshCallback onRefresh;

  @override
  State<WeatherContent> createState() => _WeatherContentState();
}

class _WeatherContentState extends State<WeatherContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sceneController;

  @override
  void initState() {
    super.initState();
    _sceneController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion && _sceneController.isAnimating) {
      _sceneController
        ..stop()
        ..value = 0.35;
    } else if (!reduceMotion && !_sceneController.isAnimating) {
      _sceneController.repeat();
    }
  }

  @override
  void dispose() {
    _sceneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weather = widget.weather;
    final condition = weather.visualCondition;
    final palette = _WeatherPalette.forCondition(condition);
    final observedAt = weather.observedAt;

    return RefreshIndicator(
      color: palette.accent,
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.large),
        children: [
          RepaintBoundary(
            child: _WeatherHero(
              weather: weather,
              condition: condition,
              palette: palette,
              animation: _sceneController,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          Row(
            children: [
              Expanded(
                child: _WeatherMetricCard(
                  icon: Icons.air_rounded,
                  label: 'WIND',
                  value: '${NumberFormatter.compact(weather.windSpeed)} km/h',
                  supportingText: _windDescription(weather.windSpeed),
                  accent: palette.metricAccent,
                ),
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: _WeatherMetricCard(
                  icon: Icons.schedule_rounded,
                  label: 'UPDATED',
                  value: observedAt == null
                      ? 'Just now'
                      : TimeFormatter.clock(observedAt),
                  supportingText: observedAt == null
                      ? 'Live conditions'
                      : NumberFormatter.date(observedAt),
                  accent: palette.metricAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xSmall),
                Text(
                  'Pull down to refresh',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _windDescription(double speed) {
    if (speed < 6) {
      return 'Light breeze';
    }
    if (speed < 20) {
      return 'Gentle wind';
    }
    if (speed < 40) {
      return 'Strong breeze';
    }
    return 'High winds';
  }
}

class _WeatherHero extends StatelessWidget {
  const _WeatherHero({
    required this.weather,
    required this.condition,
    required this.palette,
    required this.animation,
  });

  final WeatherData weather;
  final WeatherVisualCondition condition;
  final _WeatherPalette palette;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      key: Key('weather_scene_${condition.name}'),
      constraints: const BoxConstraints(minHeight: 390),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadow.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _WeatherScenePainter(
                  condition: condition,
                  animation: animation,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _GlassBadge(
                      icon: Icons.circle,
                      label: 'LIVE WEATHER',
                      iconColor: palette.accent,
                    ),
                    const Spacer(),
                    _GlassBadge(
                      icon: condition.icon,
                      label: condition.label.toUpperCase(),
                      iconColor: palette.accent,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.large),
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        weather.locationName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Center(
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.15),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: palette.accent.withValues(alpha: 0.2),
                          blurRadius: 28,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(condition.icon, size: 62, color: Colors.white),
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                Text(
                  '${weather.temperature.toStringAsFixed(1)}°',
                  textAlign: TextAlign.center,
                  style: textTheme.displayLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -3,
                    height: 0.95,
                  ),
                ),
                const SizedBox(height: AppSpacing.small),
                Text(
                  weather.description,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xSmall),
                Text(
                  condition.message,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassBadge extends StatelessWidget {
  const _GlassBadge({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherMetricCard extends StatelessWidget {
  const _WeatherMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.supportingText,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final String supportingText;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  supportingText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherPalette {
  const _WeatherPalette({
    required this.gradient,
    required this.accent,
    required this.metricAccent,
    required this.shadow,
  });

  final List<Color> gradient;
  final Color accent;
  final Color metricAccent;
  final Color shadow;

  factory _WeatherPalette.forCondition(WeatherVisualCondition condition) {
    return switch (condition) {
      WeatherVisualCondition.hot => const _WeatherPalette(
        gradient: [Color(0xFFFF6B35), Color(0xFFFF9F1C), Color(0xFFFFC857)],
        accent: Color(0xFFFFF1A8),
        metricAccent: Color(0xFFE85D04),
        shadow: Color(0xFFFF7A00),
      ),
      WeatherVisualCondition.clear => const _WeatherPalette(
        gradient: [Color(0xFF1677FF), Color(0xFF39A7FF), Color(0xFF69C6FF)],
        accent: Color(0xFFFFE66D),
        metricAccent: Color(0xFF1677FF),
        shadow: Color(0xFF1677FF),
      ),
      WeatherVisualCondition.cloudy => const _WeatherPalette(
        gradient: [Color(0xFF52677D), Color(0xFF71869B), Color(0xFFA2B4C4)],
        accent: Color(0xFFE7F1FA),
        metricAccent: Color(0xFF52677D),
        shadow: Color(0xFF52677D),
      ),
      WeatherVisualCondition.foggy => const _WeatherPalette(
        gradient: [Color(0xFF607D8B), Color(0xFF8EA6B1), Color(0xFFBECBD1)],
        accent: Color(0xFFF3FAFC),
        metricAccent: Color(0xFF607D8B),
        shadow: Color(0xFF607D8B),
      ),
      WeatherVisualCondition.rain => const _WeatherPalette(
        gradient: [Color(0xFF123A63), Color(0xFF24618C), Color(0xFF438FBA)],
        accent: Color(0xFF8DE8FF),
        metricAccent: Color(0xFF1479B8),
        shadow: Color(0xFF123A63),
      ),
      WeatherVisualCondition.winter => const _WeatherPalette(
        gradient: [Color(0xFF326891), Color(0xFF69A9C9), Color(0xFFBCE7F2)],
        accent: Color(0xFFFFFFFF),
        metricAccent: Color(0xFF3486A8),
        shadow: Color(0xFF326891),
      ),
      WeatherVisualCondition.thunderstorm => const _WeatherPalette(
        gradient: [Color(0xFF171A3D), Color(0xFF303469), Color(0xFF574B83)],
        accent: Color(0xFFFFDF6C),
        metricAccent: Color(0xFF6654A6),
        shadow: Color(0xFF171A3D),
      ),
    };
  }
}

extension on WeatherVisualCondition {
  IconData get icon {
    return switch (this) {
      WeatherVisualCondition.clear => Icons.wb_sunny_rounded,
      WeatherVisualCondition.hot => Icons.sunny,
      WeatherVisualCondition.cloudy => Icons.cloud_rounded,
      WeatherVisualCondition.foggy => Icons.foggy,
      WeatherVisualCondition.rain => Icons.water_drop_rounded,
      WeatherVisualCondition.winter => Icons.ac_unit_rounded,
      WeatherVisualCondition.thunderstorm => Icons.thunderstorm_rounded,
    };
  }

  String get label {
    return switch (this) {
      WeatherVisualCondition.clear => 'Clear',
      WeatherVisualCondition.hot => 'Hot',
      WeatherVisualCondition.cloudy => 'Cloudy',
      WeatherVisualCondition.foggy => 'Foggy',
      WeatherVisualCondition.rain => 'Rain',
      WeatherVisualCondition.winter => 'Winter',
      WeatherVisualCondition.thunderstorm => 'Storm',
    };
  }

  String get message {
    return switch (this) {
      WeatherVisualCondition.clear => 'Bright skies and comfortable conditions',
      WeatherVisualCondition.hot => 'High temperatures · remember to hydrate',
      WeatherVisualCondition.cloudy => 'Soft cloud cover across the sky',
      WeatherVisualCondition.foggy => 'Reduced visibility in the area',
      WeatherVisualCondition.rain => 'Rain is moving through the area',
      WeatherVisualCondition.winter => 'Cold conditions · keep warm outside',
      WeatherVisualCondition.thunderstorm =>
        'Storm activity nearby · take care outside',
    };
  }
}

class _WeatherScenePainter extends CustomPainter {
  _WeatherScenePainter({
    required this.condition,
    required Animation<double> animation,
  }) : _animation = animation,
       super(repaint: animation);

  final WeatherVisualCondition condition;
  final Animation<double> _animation;

  double get _progress => _animation.value;

  @override
  void paint(Canvas canvas, Size size) {
    _paintAmbientShapes(canvas, size);
    switch (condition) {
      case WeatherVisualCondition.clear:
        _paintSun(canvas, size, isHot: false);
        break;
      case WeatherVisualCondition.hot:
        _paintSun(canvas, size, isHot: true);
        _paintHeatWaves(canvas, size);
        break;
      case WeatherVisualCondition.cloudy:
        _paintClouds(canvas, size, opacity: 0.16);
        break;
      case WeatherVisualCondition.foggy:
        _paintClouds(canvas, size, opacity: 0.1);
        _paintFog(canvas, size);
        break;
      case WeatherVisualCondition.rain:
        _paintClouds(canvas, size, opacity: 0.14);
        _paintRain(canvas, size, count: 34);
        break;
      case WeatherVisualCondition.winter:
        _paintClouds(canvas, size, opacity: 0.1);
        _paintSnow(canvas, size);
        break;
      case WeatherVisualCondition.thunderstorm:
        _paintClouds(canvas, size, opacity: 0.13);
        _paintRain(canvas, size, count: 26);
        _paintLightning(canvas, size);
        break;
    }
  }

  void _paintAmbientShapes(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.055);
    canvas.drawCircle(
      Offset(size.width * 0.95, size.height * 0.83),
      108,
      paint,
    );
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.05), 72, paint);
  }

  void _paintSun(Canvas canvas, Size size, {required bool isHot}) {
    final center = Offset(size.width * 0.82, size.height * 0.28);
    final pulse = 1 + math.sin(_progress * math.pi * 2) * 0.06;
    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: isHot ? 0.12 : 0.09);
    canvas.drawCircle(center, 70 * pulse, glowPaint);

    final rayPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(_progress * math.pi * 2);
    for (var index = 0; index < 12; index++) {
      final angle = index * math.pi / 6;
      final start = Offset(math.cos(angle) * 48, math.sin(angle) * 48);
      final end = Offset(math.cos(angle) * 61, math.sin(angle) * 61);
      canvas.drawLine(start, end, rayPaint);
    }
    canvas.restore();

    canvas.drawCircle(
      center,
      34 * pulse,
      Paint()..color = Colors.white.withValues(alpha: 0.24),
    );
  }

  void _paintHeatWaves(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var line = 0; line < 3; line++) {
      final path = Path();
      final startX = size.width * (0.13 + line * 0.1);
      for (var point = 0; point <= 20; point++) {
        final y = size.height * 0.72 + point * 4.0;
        final x = startX + math.sin(point * 0.65 + _progress * math.pi * 2) * 5;
        if (point == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  void _paintClouds(Canvas canvas, Size size, {required double opacity}) {
    final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
    for (var index = 0; index < 3; index++) {
      final travel =
          (_progress * (18 + index * 5) + index * 135) % (size.width + 150);
      final center = Offset(travel - 75, size.height * (0.18 + index * 0.24));
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 132, height: 43),
        paint,
      );
      canvas.drawCircle(center.translate(-31, -15), 26, paint);
      canvas.drawCircle(center.translate(13, -21), 34, paint);
    }
  }

  void _paintFog(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 6; index++) {
      final direction = index.isEven ? 1.0 : -1.0;
      final shift = math.sin(_progress * math.pi * 2 + index) * 20 * direction;
      final y = size.height * (0.22 + index * 0.12);
      final startX = size.width * (index.isEven ? 0.06 : 0.22) + shift;
      final endX = size.width * (index.isEven ? 0.72 : 0.9) + shift;
      canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);
    }
  }

  void _paintRain(Canvas canvas, Size size, {required int count}) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < count; index++) {
      final baseX = ((index * 37) % 101) / 100 * size.width;
      final start = ((index * 53) % 113) / 113;
      final y = ((start + _progress * 1.45) % 1.12) * size.height - 22;
      final drift = math.sin(_progress * math.pi * 2 + index) * 3;
      final x = baseX + drift;
      canvas.drawLine(Offset(x, y), Offset(x - 6, y + 18), paint);
    }
  }

  void _paintSnow(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.62);
    for (var index = 0; index < 28; index++) {
      final baseX = ((index * 43) % 103) / 102 * size.width;
      final start = ((index * 61) % 109) / 109;
      final y = ((start + _progress * 0.62) % 1.08) * size.height - 12;
      final sway = math.sin(_progress * math.pi * 2 + index * 0.8) * 11;
      final radius = 1.6 + (index % 3) * 0.7;
      canvas.drawCircle(Offset(baseX + sway, y), radius, paint);
    }
  }

  void _paintLightning(Canvas canvas, Size size) {
    final firstFlash = _flashStrength(_progress, 0.08, 0.045);
    final secondFlash = _flashStrength(_progress, 0.19, 0.035);
    final strength = math.max(firstFlash, secondFlash);
    if (strength <= 0) {
      return;
    }

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white.withValues(alpha: 0.1 * strength),
    );
    final path = Path()
      ..moveTo(size.width * 0.76, size.height * 0.08)
      ..lineTo(size.width * 0.66, size.height * 0.29)
      ..lineTo(size.width * 0.75, size.height * 0.29)
      ..lineTo(size.width * 0.61, size.height * 0.51)
      ..lineTo(size.width * 0.68, size.height * 0.34)
      ..lineTo(size.width * 0.59, size.height * 0.34)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFFFE88B).withValues(alpha: strength),
    );
  }

  double _flashStrength(double value, double center, double width) {
    return (1 - (value - center).abs() / width).clamp(0.0, 1.0).toDouble();
  }

  @override
  bool shouldRepaint(covariant _WeatherScenePainter oldDelegate) {
    return oldDelegate.condition != condition;
  }
}
