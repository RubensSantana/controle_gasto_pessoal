// Opcional: componente reutilizável caso queira separar visualmente o ListTile
import 'package:flutter/material.dart';
import '../models/expense.dart';

class ExpenseTile extends StatelessWidget {
  final Expense expense;
  final String currency;
  final VoidCallback? onTap;

  const ExpenseTile({
    super.key,
    required this.expense,
    required this.currency,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(expense.description),
      subtitle: Text(expense.date.toIso8601String().split('T').first),
      trailing: Text('$currency${expense.value.toStringAsFixed(2)}'),
      onTap: onTap,
    );
  }
}
