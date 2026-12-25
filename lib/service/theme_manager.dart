import 'package:flutter/foundation.dart';

import '../core/app_theme.dart';
import 'local_database.dart';

/// Mengelola tema aktif aplikasi dan menyimpannya ke database lokal.
class ThemeManager {
  ThemeManager._([this._databaseOverride]);

  @visibleForTesting
  factory ThemeManager.forTesting({LocalDatabase? database}) {
    return ThemeManager._(database);
  }

  static ThemeManager _instance = ThemeManager._();

  static ThemeManager get instance => _instance;

  @visibleForTesting
  static void setInstanceForTesting(ThemeManager manager) {
    _instance = manager;
  }

  static const String themeSettingKey = 'app_theme_mode';

  final LocalDatabase? _databaseOverride;

  LocalDatabase get _db => _databaseOverride ?? LocalDatabase.instance;

  final ValueNotifier<AppThemeMode> themeMode = ValueNotifier<AppThemeMode>(
    AppThemeMode.light,
  );

  AppPalette get palette => AppTheme.paletteFor(themeMode.value);

  Future<void> loadSavedTheme({LocalDatabase? database}) async {
    final targetDb = database ?? _db;
    try {
      final raw = await targetDb.getSetting(themeSettingKey);
      themeMode.value = AppThemeMode.fromStorageKey(raw);
    } catch (error) {
      debugPrint('Gagal memuat tema tersimpan: $error');
    }
  }

  Future<void> setTheme(AppThemeMode mode, {LocalDatabase? database}) async {
    themeMode.value = mode;
    final targetDb = database ?? _db;
    try {
      await targetDb.setSetting(themeSettingKey, mode.storageKey);
    } catch (error) {
      debugPrint('Gagal menyimpan pilihan tema: $error');
    }
  }

  @visibleForTesting
  void disposeForTesting() {
    themeMode.dispose();
  }
}
