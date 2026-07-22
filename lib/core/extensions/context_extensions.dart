import 'package:flutter/material.dart';

extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;

  EdgeInsets get responsivePagePadding {
    final width = MediaQuery.sizeOf(this).width;
    return EdgeInsets.symmetric(
      horizontal: width >= 900 ? 24 : 16,
      vertical: 16,
    );
  }
}
