import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  bool _isDark;

  ThemeProvider(this.prefs) : _isDark = prefs.getBool('isDark') ?? false;

  bool get isDark => _isDark;

  void toggleTheme() {
    _isDark = !_isDark;
    prefs.setBool('isDark', _isDark);
    notifyListeners();
  }
}