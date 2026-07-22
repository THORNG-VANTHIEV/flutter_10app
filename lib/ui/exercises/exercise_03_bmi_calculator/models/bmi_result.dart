class BmiResult {
  const BmiResult({required this.value, required this.classification});

  final double value;
  final String classification;

  factory BmiResult.calculate({
    required double heightCentimeters,
    required double weightKilograms,
  }) {
    if (!heightCentimeters.isFinite ||
        !weightKilograms.isFinite ||
        heightCentimeters <= 0 ||
        weightKilograms <= 0) {
      throw const FormatException('Height and weight must be positive.');
    }

    final heightMeters = heightCentimeters / 100;
    final bmi = weightKilograms / (heightMeters * heightMeters);
    return BmiResult(value: bmi, classification: classify(bmi));
  }

  static String classify(double bmi) {
    if (bmi < 18.5) {
      return 'Underweight';
    }
    if (bmi < 25) {
      return 'Normal';
    }
    if (bmi < 30) {
      return 'Overweight';
    }
    return 'Obese';
  }
}
