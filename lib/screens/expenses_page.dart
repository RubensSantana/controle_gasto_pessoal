import 'package:flutter/material.dart';
import '../data/expenses_db.dart';
import '../models/expense.dart';

class ExpensesPage extends StatefulWidget {
  final String currency;
  final double dailyLimit;
  const ExpensesPage({
    super.key,
    required this.currency,
    required this.dailyLimit,
  });

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  late Future<List<Expense>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _future = ExpensesDb.instance.listExpenses();
    });
  }

  String _ymd(DateTime d) => d.toIso8601String().split('T').first;

  Future<void> _addExpenseDialog() async {
    final descCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    DateTime date = DateTime.now();

    final result = await showDialog<Expense>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova Despesa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Descrição'),
            ),
            TextField(
              controller: valueCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Valor (${widget.currency})',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Data: '),
                Text(_ymd(date)),
                const Spacer(),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      initialDate: date,
                    );
                    if (picked != null) {
                      date = picked;
                      (ctx as Element).markNeedsBuild();
                    }
                  },
                  child: const Text('Alterar'),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final desc = descCtrl.text.trim();
              final val =
                  double.tryParse(valueCtrl.text.replaceAll(',', '.')) ?? 0.0;
              if (desc.isEmpty || val <= 0) return;
              final e = Expense.create(
                description: desc,
                value: val,
                date: date,
              );
              Navigator.pop(ctx, e);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (result != null) {
      await ExpensesDb.instance.addExpense(result);
      _reload();
    }
  }

  Future<void> _editExpense(Expense e) async {
    final descCtrl = TextEditingController(text: e.description);
    final valueCtrl = TextEditingController(text: e.value.toStringAsFixed(2));
    DateTime date = e.date;

    final updated = await showDialog<Expense>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Despesa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Descrição'),
            ),
            TextField(
              controller: valueCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Valor'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Data: '),
                Text(_ymd(date)),
                const Spacer(),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      initialDate: date,
                    );
                    if (picked != null) {
                      date = picked;
                      (ctx as Element).markNeedsBuild();
                    }
                  },
                  child: const Text('Alterar'),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final desc = descCtrl.text.trim();
              final val =
                  double.tryParse(valueCtrl.text.replaceAll(',', '.')) ?? 0.0;
              if (desc.isEmpty || val <= 0) return;
              Navigator.pop(
                ctx,
                e.copyWith(
                  description: desc,
                  value: val,
                  date: date,
                  updatedAt: DateTime.now().toUtc(),
                ),
              );
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (updated != null) {
      await ExpensesDb.instance.updateExpense(updated);
      _reload();
    }
  }

  Widget _limitBanner(List<Expense> items) {
    final today = DateTime.now();
    final ymd = _ymd(today);
    final spentToday = items
        .where((e) => _ymd(e.date) == ymd)
        .fold<double>(0.0, (acc, e) => acc + e.value);

    if (widget.dailyLimit <= 0) return const SizedBox.shrink();

    final remaining = widget.dailyLimit - spentToday;
    final over = remaining < 0;

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Card(
        color: over ? Colors.red.withAlpha(30) : Colors.green.withAlpha(30),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(over ? Icons.warning_amber : Icons.check_circle_outline),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  over
                      ? 'Limite diário excedido por ${widget.currency}${(-remaining).toStringAsFixed(2)}'
                      : 'Restante hoje: ${widget.currency}${remaining.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Expense>>(
      future: _future,
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];
        return Column(
          children: [
            _limitBanner(items),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Despesas',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  FilledButton.icon(
                    onPressed: _addExpenseDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final e = items[index];
                    return Dismissible(
                      key: ValueKey(e.id),
                      background: Container(color: Colors.redAccent),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) async {
                        await ExpensesDb.instance.softDeleteById(e.id!);
                        _reload();
                      },
                      child: ListTile(
                        title: Text(e.description),
                        subtitle: Text(_ymd(e.date)),
                        trailing: Text(
                          '${widget.currency}${e.value.toStringAsFixed(2)}',
                        ),
                        onTap: () => _editExpense(e),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
