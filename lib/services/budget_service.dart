import 'package:shared_preferences/shared_preferences.dart';

class BudgetService {
  static const String _prefix = 'budget_';

  /// Kategori için bütçe limitini kaydet
  static Future<void> setBudget(String categoryId, double amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('$_prefix$categoryId', amount);
  }

  /// Kategori limitini getir (Yoksa 0 döner -> limitsiz/tanımsız)
  static Future<double> getBudget(String categoryId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('$_prefix$categoryId') ?? 0;
  }

  /// Tüm bütçeleri getir
  static Future<Map<String, double>> getAllBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_prefix));
    final Map<String, double> budgets = {};
    for (var key in keys) {
      final categoryId = key.substring(_prefix.length);
      final amount = prefs.getDouble(key) ?? 0;
      if (amount > 0) {
        budgets[categoryId] = amount;
      }
    }
    return budgets;
  }

  /// Bütçeyi sil
  static Future<void> removeBudget(String categoryId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$categoryId');
  }
}
