abstract final class InputValidators {
  static String? requiredText(String? value, {String fieldName = 'Value'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? positiveNumber(String? value, {String fieldName = 'Value'}) {
    final requiredError = requiredText(value, fieldName: fieldName);
    if (requiredError != null) {
      return requiredError;
    }

    final number = double.tryParse(value!.trim());
    if (number == null || !number.isFinite) {
      return 'Enter a valid number.';
    }
    if (number <= 0) {
      return '$fieldName must be greater than zero.';
    }
    return null;
  }
}
