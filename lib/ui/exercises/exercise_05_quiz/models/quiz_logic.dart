import 'question.dart';

abstract final class QuizLogic {
  static int scoreAnswers(List<Question> questions, List<int> selectedAnswers) {
    final answerCount = selectedAnswers.length.clamp(0, questions.length);
    var score = 0;
    for (var index = 0; index < answerCount; index++) {
      if (selectedAnswers[index] == questions[index].correctAnswerIndex) {
        score++;
      }
    }
    return score;
  }
}
