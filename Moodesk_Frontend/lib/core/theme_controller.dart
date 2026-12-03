
import 'package:flutter/material.dart';

import '../services/settings_service.dart';
import '../services/theme_preference_service.dart';

class ThemeController extends ChangeNotifier {
  ThemeController._();

  static final ThemeController instance = ThemeController._();

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode {
    if (_themeMode == ThemeMode.system) {
      return WidgetsBinding
              .instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    }

    return _themeMode == ThemeMode.dark;
  }

  String get themeModeValue {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  String get themeModeLabel {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Mode terang aktif';
      case ThemeMode.dark:
        return 'Mode gelap aktif';
      case ThemeMode.system:
        return 'Mengikuti pengaturan perangkat';
    }
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // =========================================
  // LOAD THEME FROM LOCAL STORAGE
  // =========================================

  Future<void> loadLocalThemeMode() async {
    try {
      final savedMode =
          await ThemePreferenceService.getThemeMode();

      if (savedMode != null && savedMode.isNotEmpty) {
        _themeMode = _parseThemeMode(savedMode);
      }
    } catch (error) {
      debugPrint('Gagal mengambil tema lokal: $error');
    }

    notifyListeners();
  }

  // =========================================
  // LOAD THEME FROM DATABASE AFTER LOGIN
  // =========================================

  Future<void> loadThemeMode() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      final result = await SettingsService.getSettings();

      if (result['success'] == true) {
        final data = result['data'];

        if (data is Map && data['theme_mode'] != null) {
          _themeMode = _parseThemeMode(
            data['theme_mode'].toString(),
          );

          // Sinkronkan tema akun ke penyimpanan lokal.
          try {
            await ThemePreferenceService.saveThemeMode(
              themeModeToString(_themeMode),
            );
          } catch (storageError) {
            debugPrint(
              'Gagal menyimpan tema lokal: $storageError',
            );
          }
        }
      }
    } catch (error) {
      debugPrint('Gagal mengambil mode tampilan: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // =========================================
  // UPDATE THEME TO DATABASE AND LOCAL STORAGE
  // =========================================

  Future<Map<String, dynamic>> setThemeMode(
    ThemeMode mode,
  ) async {
    final previousMode = _themeMode;

    _themeMode = mode;
    notifyListeners();

    try {
      final result = await SettingsService.updateSettings(
        themeMode: themeModeToString(mode),
      );

      if (result['success'] == true) {
        final data = result['data'];

        if (data is Map && data['theme_mode'] != null) {
          _themeMode = _parseThemeMode(
            data['theme_mode'].toString(),
          );
        }

        // Simpan pilihan tema ke perangkat.
        try {
          await ThemePreferenceService.saveThemeMode(
            themeModeToString(_themeMode),
          );
        } catch (storageError) {
          debugPrint(
            'Gagal menyimpan tema lokal: $storageError',
          );
        }

        notifyListeners();
      } else {
        // Kembalikan tema jika penyimpanan database gagal.
        _themeMode = previousMode;
        notifyListeners();
      }

      return result;
    } catch (error) {
      _themeMode = previousMode;
      notifyListeners();

      debugPrint('Gagal menyimpan mode tampilan: $error');

      return {
        'success': false,
        'message': 'Gagal menyimpan mode tampilan.',
      };
    }
  }

  // =========================================
  // CONVERT THEME TO STRING
  // =========================================

  String themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  // =========================================
  // COMPATIBILITY WITH OLD SWITCH
  // =========================================

  Future<void> setDarkMode(bool value) async {
    await setThemeMode(
      value ? ThemeMode.dark : ThemeMode.light,
    );
  }

  Future<void> toggleTheme() async {
    await setDarkMode(!isDarkMode);
  }
}
