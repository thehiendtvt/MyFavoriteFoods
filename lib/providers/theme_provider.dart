import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Sáng / tối, được nhớ lại ở lần mở sau.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  void load() {
    _mode = StorageService.getThemeMode();
    notifyListeners();
  }

  void toggle({required bool currentlyDark}) {
    _mode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    StorageService.setThemeMode(_mode);
    notifyListeners();
  }
}
