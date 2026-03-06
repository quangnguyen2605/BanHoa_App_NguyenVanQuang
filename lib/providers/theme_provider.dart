import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.light;

  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // Load theme from storage
  Future<void> loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);
      
      if (savedTheme != null) {
        _themeMode = savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;
        debugPrint('Loaded theme: $_themeMode');
      } else {
        _themeMode = ThemeMode.light;
        debugPrint('Using default theme: light');
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading theme: $e');
      _themeMode = ThemeMode.light;
      notifyListeners();
    }
  }

  // Save theme to storage
  Future<void> saveTheme(ThemeMode theme) async {
    try {
      _themeMode = theme;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, theme == ThemeMode.dark ? 'dark' : 'light');
      debugPrint('Saved theme: $_themeMode');
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving theme: $e');
    }
  }

  // Toggle theme
  Future<void> toggleTheme() async {
    final newTheme = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await saveTheme(newTheme);
  }

  // Get theme data for display
  Map<String, dynamic> get themeData => {
    'mode': _themeMode == ThemeMode.dark ? 'dark' : 'light',
    'isDark': isDarkMode,
    'displayName': _themeMode == ThemeMode.dark ? 'Tối' : 'Sáng',
    'icon': _themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
  };

  // Get appropriate app bar color
  Color get appBarColor => _themeMode == ThemeMode.dark ? Colors.grey[900]! : Colors.pinkAccent;
  
  // Get appropriate scaffold color
  Color get scaffoldColor => _themeMode == ThemeMode.dark ? Colors.grey[850]! : Colors.white;
  
  // Get appropriate text color
  Color get textColor => _themeMode == ThemeMode.dark ? Colors.white : Colors.black;
  
  // Get appropriate card color
  Color get cardColor => _themeMode == ThemeMode.dark ? Colors.grey[800]! : Colors.white;
}
