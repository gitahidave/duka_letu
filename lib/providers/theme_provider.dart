import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeProvider() {
    _loadTheme();
  }

  // Read the saved choice when the app starts
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(AppConstants.themeKey) ?? false;
    notifyListeners();
  }

  // Called by the switch
  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    notifyListeners(); // rebuild the UI now

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.themeKey, value); // save for next launch
  }
}