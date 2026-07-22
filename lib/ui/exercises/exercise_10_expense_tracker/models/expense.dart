enum ExpenseCategory { food, transport, study, shopping, health, other }

extension ExpenseCategoryLabel on ExpenseCategory {
  String get label {
    return switch (this) {
      ExpenseCategory.food => 'Food',
      ExpenseCategory.transport => 'Transport',
      ExpenseCategory.study => 'Study',
      ExpenseCategory.shopping => 'Shopping',
      ExpenseCategory.health => 'Health',
      ExpenseCategory.other => 'Other',
    };
  }
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final ExpenseCategory category;
}

double calculateExpenseTotal(Iterable<Expense> expenses) {
  return expenses.fold<double>(0, (sum, expense) => sum + expense.amount);
}
