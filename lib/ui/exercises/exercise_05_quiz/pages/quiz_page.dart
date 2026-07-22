import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../data/question_data.dart';
import '../widgets/answer_button.dart';
import '../widgets/quiz_result_view.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _currentIndex = 0;
  int _score = 0;
  bool _isFinished = false;
  bool _answerLocked = false;

  bool get _hasValidQuestions =>
      quizQuestions.isNotEmpty &&
      quizQuestions.every((question) => question.isValid);

  void _answer(int selectedIndex) {
    if (_answerLocked || _isFinished) {
      return;
    }
    _answerLocked = true;
    final question = quizQuestions[_currentIndex];

    setState(() {
      if (selectedIndex == question.correctAnswerIndex) {
        _score++;
      }
      if (_currentIndex == quizQuestions.length - 1) {
        _isFinished = true;
      } else {
        _currentIndex++;
      }
      _answerLocked = false;
    });
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _isFinished = false;
      _answerLocked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ExercisePageScaffold(
      title: 'Quiz App',
      body: !_hasValidQuestions
          ? const AppErrorState(
              title: 'Quiz unavailable',
              message: 'The question data is invalid.',
            )
          : _isFinished
          ? QuizResultView(
              score: _score,
              total: quizQuestions.length,
              onRestart: _restart,
            )
          : _buildQuestion(context),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final question = quizQuestions[_currentIndex];
    final progress = (_currentIndex + 1) / quizQuestions.length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question ${_currentIndex + 1} of ${quizQuestions.length}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.small),
          LinearProgressIndicator(value: progress),
          const SizedBox(height: AppSpacing.xLarge),
          Text(
            question.text,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.large),
          for (var index = 0; index < question.options.length; index++) ...[
            AnswerButton(
              key: ValueKey('quiz_answer_$index'),
              label: question.options[index],
              onPressed: _answerLocked ? null : () => _answer(index),
            ),
            const SizedBox(height: AppSpacing.small),
          ],
        ],
      ),
    );
  }
}
