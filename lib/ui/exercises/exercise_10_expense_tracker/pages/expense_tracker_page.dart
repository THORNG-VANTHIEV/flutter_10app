import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/exercise_page_scaffold.dart';
import '../models/expense.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/expense_summary_card.dart';
import '../widgets/expense_tile.dart';

class ExpenseTrackerPage extends StatefulWidget {
  const ExpenseTrackerPage({super.key});

  @override
  State<ExpenseTrackerPage> createState() => _ExpenseTrackerPageState();
}

class _ExpenseTrackerPageState extends State<ExpenseTrackerPage> {
  final List<Expense> _expenses = [];

  Future<void> _showAddExpenseSheet() async {
    final expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const AddExpenseSheet(),
    );
    if (expense != null && mounted) {
      setState(() => _expenses.insert(0, expense));
    }
  }

  void _deleteExpense(Expense expense) {
    final index = _expenses.indexWhere((item) => item.id == expense.id);
    if (index == -1) {
      return;
    }
    setState(() => _expenses.removeAt(index));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed “${expense.title}”'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) {
                return;
              }
              setState(
                () =>
                    _expenses.insert(index.clamp(0, _expenses.length), expense),
              );
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final total = calculateExpenseTotal(_expenses);
    return ExercisePageScaffold(
      title: 'Expense Tracker',
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('expense_add_button'),
        onPressed: _showAddExpenseSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: Column(
        children: [
          ExpenseSummaryCard(total: total, expenseCount: _expenses.length),
          const SizedBox(height: AppSpacing.medium),
          Expanded(
            child: _expenses.isEmpty
                ? const AppEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No expenses recorded',
                    message: 'Tap + to add your first expense.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: _expenses.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.small),
                    itemBuilder: (context, index) {
                      final expense = _expenses[index];
                      return Dismissible(
                        key: ValueKey(expense.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(
                            right: AppSpacing.large,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete_outline),
                        ),
                        onDismissed: (_) => _deleteExpense(expense),
                        child: ExpenseTile(expense: expense),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
