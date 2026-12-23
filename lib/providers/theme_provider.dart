import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_themes.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService _storage;
  late AppThemeData _current;

  ThemeProvider(this._storage) {
    _current = AppThemes.byId(_storage.getThemeId());
  }

  AppThemeData get current => _current;
  List<AppThemeData> get allThemes => AppThemes.all;

  Future<void> setTheme(String themeId) async {
    final next = AppThemes.byId(themeId);
    if (next.id == _current.id) return;
    _current = next;
    await _storage.setThemeId(next.id);
    notifyListeners();
  }
}
