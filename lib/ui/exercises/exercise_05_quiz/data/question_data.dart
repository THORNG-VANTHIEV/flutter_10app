import '../models/question.dart';

const quizQuestions = <Question>[
  Question(
    text: 'Which widget stores mutable state?',
    options: ['StatefulWidget', 'StatelessWidget', 'Text', 'Icon'],
    correctAnswerIndex: 0,
  ),
  Question(
    text: 'Which method tells Flutter to rebuild after state changes?',
    options: ['runApp', 'setState', 'dispose', 'initState'],
    correctAnswerIndex: 1,
  ),
  Question(
    text: 'Which widget efficiently builds a scrolling list?',
    options: ['Stack', 'ListView.builder', 'Divider', 'Padding'],
    correctAnswerIndex: 1,
  ),
  Question(
    text: 'Where should a periodic timer normally be cancelled?',
    options: ['build', 'createState', 'dispose', 'main'],
    correctAnswerIndex: 2,
  ),
  Question(
    text: 'Which Dart feature protects against unexpected null values?',
    options: ['Hot reload', 'Null safety', 'Material 3', 'Hero tags'],
    correctAnswerIndex: 1,
  ),
];
