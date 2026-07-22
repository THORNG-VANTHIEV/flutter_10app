class Question {
  const Question({
    required this.text,
    required this.options,
    required this.correctAnswerIndex,
  });

  final String text;
  final List<String> options;
  final int correctAnswerIndex;

  bool get isValid =>
      options.length >= 2 &&
      correctAnswerIndex >= 0 &&
      correctAnswerIndex < options.length;
}
