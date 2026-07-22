abstract final class NumberFormatter {
  static String compact(double value) {
    if (!value.isFinite) {
      return 'Error';
    }
    if ((value - value.round()).abs() < 0.000000001) {
      return value.round().toString();
    }

    return value
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static String currency(double value) {
    final formatted = value.toStringAsFixed(2);
    return '\$$formatted';
  }

  static String date(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day/$month/${value.year}';
  }
}
