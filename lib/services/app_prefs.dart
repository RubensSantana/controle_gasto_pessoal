import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  static const _currencyKey = 'currency';
  static const _dailyLimitKey = 'daily_limit';

  static Future<void> setCurrency(String cur) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_currencyKey, cur);
  }

  static Future<void> setDailyLimit(double value) async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble(_dailyLimitKey, value);
  }

  static Future<String> getCurrency() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_currencyKey) ?? 'R\$';
  }

  static Future<double> getDailyLimit() async {
    final p = await SharedPreferences.getInstance();
    return p.getDouble(_dailyLimitKey) ?? 0.0;
  }
}
