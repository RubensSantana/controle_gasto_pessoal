import 'package:flutter/material.dart';
import '../services/app_prefs.dart';
import 'expenses_page.dart';
import 'settings_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String currency = 'R\$';
  double dailyLimit = 0.0;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final c = await AppPrefs.getCurrency();
    final l = await AppPrefs.getDailyLimit();
    setState(() {
      currency = c;
      dailyLimit = l;
    });
  }

  void _onPrefsChanged(String c, double l) {
    setState(() {
      currency = c;
      dailyLimit = l;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ExpensesPage(currency: currency, dailyLimit: dailyLimit),
      SettingsPage(
        initialCurrency: currency,
        initialDailyLimit: dailyLimit,
        onChanged: _onPrefsChanged,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Gastos de Viagem (Offline)')),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.attach_money),
            label: 'Despesas',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Configurações',
          ),
        ],
      ),
    );
  }
}
