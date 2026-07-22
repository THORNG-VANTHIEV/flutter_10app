import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../../../../core/widgets/primary_button.dart';
import '../models/bmi_result.dart';
import '../widgets/bmi_result_card.dart';

class BmiCalculatorPage extends StatefulWidget {
  const BmiCalculatorPage({super.key});

  @override
  State<BmiCalculatorPage> createState() => _BmiCalculatorPageState();
}

class _BmiCalculatorPageState extends State<BmiCalculatorPage> {
  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  BmiResult? _result;

  void _calculate() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _result = null);
      return;
    }

    final height = double.parse(_heightController.text.trim());
    final weight = double.parse(_weightController.text.trim());
    setState(() {
      _result = BmiResult.calculate(
        heightCentimeters: height,
        weightKilograms: weight,
      );
    });
  }

  void _reset() {
    _heightController.clear();
    _weightController.clear();
    _formKey.currentState?.reset();
    setState(() => _result = null);
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExercisePageScaffold(
      title: 'BMI Calculator',
      actions: [
        IconButton(
          tooltip: 'Clear form',
          onPressed: _reset,
          icon: const Icon(Icons.refresh),
        ),
      ],
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Enter your measurements',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.small),
              const Text('BMI is a simple height-to-weight screening measure.'),
              const SizedBox(height: AppSpacing.large),
              TextFormField(
                key: const Key('bmi_height'),
                controller: _heightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Height',
                  suffixText: 'cm',
                  prefixIcon: Icon(Icons.height),
                ),
                validator: (value) =>
                    InputValidators.positiveNumber(value, fieldName: 'Height'),
              ),
              const SizedBox(height: AppSpacing.medium),
              TextFormField(
                key: const Key('bmi_weight'),
                controller: _weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Weight',
                  suffixText: 'kg',
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                ),
                validator: (value) =>
                    InputValidators.positiveNumber(value, fieldName: 'Weight'),
              ),
              const SizedBox(height: AppSpacing.large),
              PrimaryButton(
                key: const Key('bmi_calculate'),
                label: 'Calculate BMI',
                icon: Icons.calculate,
                onPressed: _calculate,
              ),
              if (_result != null) ...[
                const SizedBox(height: AppSpacing.large),
                BmiResultCard(result: _result!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
