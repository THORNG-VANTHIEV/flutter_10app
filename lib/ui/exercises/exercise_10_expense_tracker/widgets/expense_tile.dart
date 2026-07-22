import 'package:flutter/material.dart';

import '../../../../core/utils/number_formatter.dart';
import '../models/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({required this.expense, super.key});

  final Expense expense;

  IconData _categoryIcon() {
    return switch (expense.category) {
      ExpenseCategory.food => Icons.restaurant_outlined,
      ExpenseCategory.transport => Icons.directions_bus_outlined,
      ExpenseCategory.study => Icons.school_outlined,
      ExpenseCategory.shopping => Icons.shopping_bag_outlined,
      ExpenseCategory.health => Icons.medical_services_outlined,
      ExpenseCategory.other => Icons.category_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: ListTile(
        leading: CircleAvatar(child: Icon(_categoryIcon())),
        title: Text(expense.title),
        subtitle: Text(
          '${expense.category.label} • ${NumberFormatter.date(expense.date)}',
        ),
        trailing: Text(
          NumberFormatter.currency(expense.amount),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
