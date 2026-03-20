
import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  ThemeData _themeData = ThemeData.light();

  ThemeData get themeData => _themeData;

  void setLightMode() {
    _themeData = ThemeData.light();
    notifyListeners();
  }

  void setDarkMode() {
    _themeData = ThemeData.dark();
    notifyListeners();
  }
}
