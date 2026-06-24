import 'package:flutter/material.dart';
import '../services/hive_service.dart';

/// Manages light/dark theme state and persists the user's preference
/// in Hive so it survives app restarts.
class ThemeProvider extends ChangeNotifier {
  static const String _darkModeKey = 'isDarkMode';

  bool _isDarkMode = false;

  /// Loads the saved theme preference as soon as the provider is created.
  ThemeProvider() {
    _loadThemeFromHive();
  }

  bool get isDarkMode => _isDarkMode;

  /// Convenience getter for directly wiring into MaterialApp's themeMode.
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void _loadThemeFromHive() {
    final saved = HiveService.settingsBox.get(
      _darkModeKey,
      defaultValue: false,
    );
    _isDarkMode = saved is bool ? saved : false;
    notifyListeners();
  }

  /// Flips the current theme and saves the new preference to Hive.
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await HiveService.settingsBox.put(_darkModeKey, _isDarkMode);
    notifyListeners();
  }

  /// Light theme definition: clean, modern, Material 3 styling.
  static ThemeData get lightTheme {
    const seedColor = Color(0xFF5B5FEF);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF7F8FC),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: seedColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  /// Dark theme definition, mirroring the light theme's shapes/spacing.
  static ThemeData get darkTheme {
    const seedColor = Color(0xFF8A8DFF);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF121318),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF1E1F26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E1F26),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: seedColor,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
