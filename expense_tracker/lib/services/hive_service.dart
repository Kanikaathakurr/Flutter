import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense_model.dart';
import '../models/income_model.dart';

/// Centralized service for everything Hive-related.
///
/// Call [HiveService.init] once at app startup (before [runApp]) to
/// initialize Hive, register all type adapters, and open every box the
/// app needs. Other parts of the app should access boxes through the
/// static getters below rather than calling `Hive.box(...)` directly,
/// keeping box names defined in exactly one place.
class HiveService {
  static const String expenseBoxName = 'expenses_box';
  static const String incomeBoxName = 'incomes_box';
  static const String settingsBoxName = 'settings_box';

  /// Initializes Hive, registers adapters, and opens all boxes.
  /// Must be awaited before the app starts rendering any screen that
  /// reads from Hive.
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters only if they have not been registered yet.
    // This guards against accidental double-initialization.
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ExpenseModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(IncomeModelAdapter());
    }

    await Hive.openBox<ExpenseModel>(expenseBoxName);
    await Hive.openBox<IncomeModel>(incomeBoxName);
    await Hive.openBox(settingsBoxName);
  }

  /// Box holding all [ExpenseModel] records, keyed by record id.
  static Box<ExpenseModel> get expenseBox =>
      Hive.box<ExpenseModel>(expenseBoxName);

  /// Box holding all [IncomeModel] records, keyed by record id.
  static Box<IncomeModel> get incomeBox => Hive.box<IncomeModel>(incomeBoxName);

  /// Box holding simple key-value app settings (e.g. dark mode flag).
  static Box get settingsBox => Hive.box(settingsBoxName);
}
