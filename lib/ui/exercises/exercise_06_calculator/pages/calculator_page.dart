import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../models/calculator_engine.dart';
import '../widgets/calculator_button.dart';
import '../widgets/calculator_display.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  static const _buttons = <String>[
    'C',
    '÷',
    '×',
    '⌫',
    '7',
    '8',
    '9',
    '-',
    '4',
    '5',
    '6',
    '+',
    '1',
    '2',
    '3',
    '=',
    '+/-',
    '0',
    '.',
    '%',
  ];

  String _display = '0';
  double? _firstOperand;
  String? _operator;
  bool _startsNewNumber = true;
  String? _expression;

  void _clear() {
    setState(() {
      _display = '0';
      _firstOperand = null;
      _operator = null;
      _startsNewNumber = true;
      _expression = null;
    });
  }

  void _inputDigit(String digit) {
    setState(() {
      if (_display == 'Error' || _startsNewNumber) {
        _display = digit;
        _startsNewNumber = false;
      } else if (_display.length < 16) {
        _display = _display == '0' ? digit : _display + digit;
      }
    });
  }

  void _inputDecimal() {
    setState(() {
      if (_display == 'Error' || _startsNewNumber) {
        _display = '0.';
        _startsNewNumber = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _selectOperator(String nextOperator) {
    final current = double.tryParse(_display);
    if (current == null) {
      _clear();
      return;
    }
    setState(() {
      _firstOperand = current;
      _operator = nextOperator;
      _expression = '${NumberFormatter.compact(current)} $nextOperator';
      _startsNewNumber = true;
    });
  }

  void _evaluate() {
    final first = _firstOperand;
    final operator = _operator;
    final second = double.tryParse(_display);
    if (first == null || operator == null || second == null) {
      return;
    }

    setState(() {
      try {
        final result = CalculatorEngine.evaluate(first, second, operator);
        _expression =
            '${NumberFormatter.compact(first)} $operator ${NumberFormatter.compact(second)} =';
        _display = NumberFormatter.compact(result);
      } on CalculatorException {
        _expression = 'Division by zero';
        _display = 'Error';
      }
      _firstOperand = null;
      _operator = null;
      _startsNewNumber = true;
    });
  }

  void _backspace() {
    if (_startsNewNumber || _display == 'Error') {
      return;
    }
    setState(() {
      if (_display.length <= 1 ||
          (_display.length == 2 && _display.startsWith('-'))) {
        _display = '0';
        _startsNewNumber = true;
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  void _toggleSign() {
    final value = double.tryParse(_display);
    if (value == null || value == 0) {
      return;
    }
    setState(() => _display = NumberFormatter.compact(-value));
  }

  void _percent() {
    final value = double.tryParse(_display);
    if (value == null) {
      return;
    }
    setState(() {
      _display = NumberFormatter.compact(value / 100);
      _startsNewNumber = true;
    });
  }

  void _handleButton(String label) {
    switch (label) {
      case 'C':
        _clear();
      case '⌫':
        _backspace();
      case '.':
        _inputDecimal();
      case '+/-':
        _toggleSign();
      case '%':
        _percent();
      case '=':
        _evaluate();
      case '+':
      case '-':
      case '×':
      case '÷':
        _selectOperator(label);
      default:
        _inputDigit(label);
    }
  }

  Widget _buildKeypad({ScrollPhysics? physics}) {
    return GridView.builder(
      primary: false,
      padding: EdgeInsets.zero,
      physics: physics,
      itemCount: _buttons.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: AppSpacing.small,
        mainAxisSpacing: AppSpacing.small,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        final label = _buttons[index];
        final isOperator = const {'÷', '×', '-', '+', '='}.contains(label);
        return CalculatorButton(
          key: ValueKey('calculator_button_$label'),
          label: label,
          isOperator: isOperator,
          isDestructive: label == 'C',
          onPressed: () => _handleButton(label),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExercisePageScaffold(
      title: 'Calculator',
      body: LayoutBuilder(
        builder: (context, constraints) {
          const columnCount = 4;
          const rowCount = 5;
          const minimumDisplayHeight = 130.0;
          const maximumContentWidth = 520.0;
          final contentWidth = math.min(
            constraints.maxWidth,
            maximumContentWidth,
          );
          final buttonWidth =
              (contentWidth - (columnCount - 1) * AppSpacing.small) /
              columnCount;
          final buttonHeight = buttonWidth / 1.15;
          final keypadHeight =
              rowCount * buttonHeight + (rowCount - 1) * AppSpacing.small;
          final requiredHeight =
              minimumDisplayHeight + AppSpacing.medium + keypadHeight;
          final keypadFits = constraints.maxHeight >= requiredHeight;

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: contentWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  if (keypadFits)
                    Expanded(
                      child: CalculatorDisplay(
                        value: _display,
                        expression: _expression,
                      ),
                    )
                  else
                    CalculatorDisplay(value: _display, expression: _expression),
                  const SizedBox(height: AppSpacing.medium),
                  if (keypadFits)
                    SizedBox(
                      height: keypadHeight,
                      child: _buildKeypad(
                        physics: const NeverScrollableScrollPhysics(),
                      ),
                    )
                  else
                    Expanded(
                      child: _buildKeypad(
                        physics: const BouncingScrollPhysics(),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
