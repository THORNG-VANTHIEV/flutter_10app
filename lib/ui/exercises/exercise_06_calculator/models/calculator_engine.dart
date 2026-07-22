class CalculatorEngine {
  const CalculatorEngine._();

  static double evaluate(double first, double second, String operator) {
    return switch (operator) {
      '+' => first + second,
      '-' => first - second,
      '×' => first * second,
      '÷' when second == 0 => throw const CalculatorException(
        'Cannot divide by zero.',
      ),
      '÷' => first / second,
      _ => throw CalculatorException('Unknown operator: $operator'),
    };
  }
}

class CalculatorException implements Exception {
  const CalculatorException(this.message);

  final String message;

  @override
  String toString() => message;
}
