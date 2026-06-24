import 'package:flutter/foundation.dart';
import '../models/income_model.dart';
import '../services/hive_service.dart';

/// Holds all income-related state and business logic.
///
/// Mirrors the structure of [ExpenseProvider]: screens call methods here
/// instead of touching Hive directly, and every mutation calls
/// [notifyListeners] so the UI stays in sync.
class IncomeProvider extends ChangeNotifier {
  /// All income records currently in Hive, newest first.
  List<IncomeModel> get incomes {
    final list = HiveService.incomeBox.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Sum of every income record ever recorded.
  double get totalIncome =>
      incomes.fold(0.0, (sum, income) => sum + income.amount);

  /// Sum of income recorded in the current calendar month.
  double get monthlyIncome {
    final now = DateTime.now();
    return incomes
        .where((i) => i.date.year == now.year && i.date.month == now.month)
        .fold(0.0, (sum, i) => sum + i.amount);
  }

  /// Persists a brand-new income record to Hive and refreshes listeners.
  Future<void> addIncome(IncomeModel income) async {
    await HiveService.incomeBox.put(income.id, income);
    notifyListeners();
  }

  /// Persists changes to an existing income record (already mutated in
  /// place) back to Hive via [HiveObject.save].
  Future<void> updateIncome(IncomeModel income) async {
    await income.save();
    notifyListeners();
  }

  /// Removes an income record from Hive by its id and refreshes listeners.
  Future<void> deleteIncome(String id) async {
    await HiveService.incomeBox.delete(id);
    notifyListeners();
  }
}
