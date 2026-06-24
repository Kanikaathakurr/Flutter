import 'package:flutter/foundation.dart';
import '../models/expense_model.dart';
import '../services/hive_service.dart';

/// Holds all expense-related state and business logic.
///
/// Screens never touch Hive directly for expenses — they call methods on
/// this provider, which writes to Hive and then calls [notifyListeners]
/// so every listening widget rebuilds with the latest data.
class ExpenseProvider extends ChangeNotifier {
  /// Fixed list of expense categories used across Add/Edit/Filter UI.
  static const List<String> categories = [
    'Food',
    'Travel',
    'Shopping',
    'Bills',
    'Health',
    'Entertainment',
    'Education',
    'Other',
  ];

  String _searchQuery = '';
  String _categoryFilter = 'All';

  /// All expenses currently in Hive, newest first.
  List<ExpenseModel> get expenses {
    final list = HiveService.expenseBox.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  String get searchQuery => _searchQuery;
  String get categoryFilter => _categoryFilter;

  /// Expenses after applying the active search query and category filter.
  /// Used by the Expense History screen so the list updates instantly.
  List<ExpenseModel> get filteredExpenses {
    return expenses.where((expense) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          expense.description.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
      final matchesCategory =
          _categoryFilter == 'All' || expense.category == _categoryFilter;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  /// Sum of every expense ever recorded.
  double get totalExpense =>
      expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  /// Sum of expenses recorded in the current calendar month.
  double get monthlyExpense {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Category -> total amount map, used to feed the pie chart.
  /// Only categories with at least one expense are included.
  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (final expense in expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  /// Updates the search query and notifies listeners so the
  /// Expense History list rebuilds with the new filter applied.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Updates the active category filter ('All' means no filtering).
  void setCategoryFilter(String category) {
    _categoryFilter = category;
    notifyListeners();
  }

  /// Persists a brand-new expense to Hive and refreshes listeners.
  Future<void> addExpense(ExpenseModel expense) async {
    await HiveService.expenseBox.put(expense.id, expense);
    notifyListeners();
  }

  /// Persists changes to an existing expense (already mutated in place)
  /// back to Hive. Relies on [HiveObject.save] since [ExpenseModel]
  /// extends HiveObject.
  Future<void> updateExpense(ExpenseModel expense) async {
    await expense.save();
    notifyListeners();
  }

  /// Removes an expense from Hive by its id and refreshes listeners.
  Future<void> deleteExpense(String id) async {
    await HiveService.expenseBox.delete(id);
    notifyListeners();
  }
}
