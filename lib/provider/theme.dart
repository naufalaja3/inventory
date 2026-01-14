import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  
  ThemeProvider() {
    _loadThemeFromPrefs();
  }

  bool get isDarkMode => _isDarkMode;

  ThemeData get themeData {
    return _isDarkMode ? _darkTheme : _lightTheme;
  }

  // Light Theme
  final ThemeData _lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: Color(0xFF5B7FC7),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Color(0xFF5B7FC7),
      primary: Color(0xFF5B7FC7),
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: Color(0xFFF5F5F5),
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFF5B7FC7),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
    ),
  );

  // Dark Theme
  final ThemeData _darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: Color(0xFF5B7FC7),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Color(0xFF5B7FC7),
      primary: Color(0xFF5B7FC7),
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: Color(0xFF1E1E1E),
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFF2D2D2D),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Color(0xFF2D2D2D),
      elevation: 2,
    ),
    // Text theme untuk label (tetap putih di dark mode)
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white),
      titleMedium: TextStyle(color: Colors.white),
      labelLarge: TextStyle(color: Colors.white),
    ),
  );

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveThemeToPrefs();
    notifyListeners();
  }

  Future<void> _saveThemeToPrefs() async {
    final box = await Hive.openBox('settings');
    await box.put('isDarkMode', _isDarkMode);
  }

  Future<void> _loadThemeFromPrefs() async {
    final box = await Hive.openBox('settings');
    _isDarkMode = box.get('isDarkMode', defaultValue: false);
    notifyListeners();
  }
}