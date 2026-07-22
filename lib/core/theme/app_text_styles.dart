import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static const heroNumber = TextStyle(
    fontSize: 64,
    fontWeight: FontWeight.w700,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  static const timer = TextStyle(
    fontSize: 54,
    fontWeight: FontWeight.w600,
    letterSpacing: 2,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );
}
