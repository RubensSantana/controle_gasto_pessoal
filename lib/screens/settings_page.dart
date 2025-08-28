import 'package:flutter/material.dart';
import '../services/app_prefs.dart';

class SettingsPage extends StatefulWidget {
  final String initialCurrency;
  final double initialDailyLimit;
  final void Function(String, double) onChanged;

  const SettingsPage({
    super.key,
    required this.initialCurrency,
    required this.initialDailyLimit,
    required this.onChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late String _currency;
  late TextEditingController _limitCtrl;

  @override
  void initState() {
    super.initState();
    _currency = widget.initialCurrency;
    _limitCtrl = TextEditingController(
      text: widget.initialDailyLimit == 0
          ? ''
          : widget.initialDailyLimit.toStringAsFixed(2),
    );
  }

  Future<void> _save() async {
    final limit = double.tryParse(_limitCtrl.text.replaceAll(',', '.')) ?? 0.0;
    await AppPrefs.setCurrency(_currency);
    await AppPrefs.setDailyLimit(limit);
    widget.onChanged(_currency, limit);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Preferências salvas')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Moeda padrão',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final c in const ['R\$', '€', '\$'])
                ChoiceChip(
                  label: Text(c),
                  selected: _currency == c,
                  onSelected: (_) => setState(() => _currency = c),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Limite diário'),
          TextField(
            controller: _limitCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              prefixText: _currency,
              hintText: 'Ex.: 150.00',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Salvar'),
          ),
          const SizedBox(height: 16),
          const Text(
            'As preferências são salvas localmente (SharedPreferences) e reabertas na inicialização.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
