import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/expense_provider.dart';
import 'providers/income_provider.dart';
import 'providers/theme_provider.dart';
import 'services/hive_service.dart';
import 'screens/home_screen.dart';

/// App entry point.
///
/// Hive must be fully initialized (adapters registered, boxes opened)
/// *before* [runApp] is called, since every provider's getters read
/// directly from Hive boxes. Awaiting [HiveService.init] here guarantees
/// the boxes exist before any widget tries to read from them.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const ExpenseTrackerApp());
}

/// Root widget of the application.
///
/// Sets up all three providers (Expense, Income, Theme) above the
/// [MaterialApp] so every screen in the widget tree can access them via
/// `context.watch`/`context.read`/[Consumer].
class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => IncomeProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Expense Tracker',
            debugShowCheckedModeBanner: false,
            theme: ThemeProvider.lightTheme,
            darkTheme: ThemeProvider.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
